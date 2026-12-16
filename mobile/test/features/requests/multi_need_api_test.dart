import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/beneficiary_profile_hint.dart';
import 'package:mobile/features/auth/domain/session_repository.dart';
import 'package:mobile/features/auth/domain/session_failure.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/requests/data/multi_need_remote_data_source.dart';
import 'package:mobile/features/requests/data/multi_need_repository_impl.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';

void main() {
  late Dio dio;
  late DemoAdapter adapter;
  late DemoSession session;
  late MultiNeedRepositoryImpl repository;
  setUp(() {
    adapter = DemoAdapter();
    session = DemoSession();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;
    repository = MultiNeedRepositoryImpl(
      MultiNeedRemoteDataSource(dio),
      session,
    );
  });
  tearDown(() => dio.close(force: true));

  test(
    'loads current catalog pages and parses standard IDs plus units',
    () async {
      adapter.respond = (request) => response(200, {
        'items': [catalogJson],
        'nextCursor': null,
      });
      final result = await repository.loadCatalog();
      expect(adapter.requests.single.path, '/api/v1/catalog/current');
      expect(result.single.standardVersionId, 'version-a');
      expect(result.single.components.single.unit, 'kg');
    },
  );

  test(
    'posts exact multi-need contract with current profile, cookie session and CSRF header',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/auth/antiforgery' => response(200, {
          'requestToken': 'fictional-csrf',
          'headerName': 'X-CSRF-TOKEN',
        }),
        '/api/v1/requests' => response(201, requestJson),
        _ => response(404, {}),
      };
      final result = await repository.submit(
        submission,
        profileHint: const BeneficiaryProfileHint(
          accountId: 'fictional-user',
          beneficiaryId: 'fictional-beneficiary',
        ),
      );
      final post = adapter.requests.last;
      expect(post.path, '/api/v1/requests');
      expect(post.headers['X-CSRF-TOKEN'], 'fictional-csrf');
      expect(post.body, {
        'beneficiaryId': 'fictional-beneficiary',
        'description': 'Fictional household request',
        'authorityConfirmed': true,
        'sharingAgreed': true,
        'needs': [
          {'standardVersionId': 'version-a', 'quantity': 2.5},
          {'standardVersionId': 'version-b', 'quantity': 1},
        ],
      });
      expect(result.reference, 'REQ-FICTIONAL-42');
      expect(result.needs, hasLength(2));
    },
  );

  test(
    'submits one selected standard through the multi-need contract',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/auth/antiforgery' => response(200, {
          'requestToken': 'fictional-csrf',
          'headerName': 'X-CSRF-TOKEN',
        }),
        '/api/v1/requests' => response(201, requestJson),
        _ => response(404, {}),
      };
      await repository.submit(
        const MultiNeedSubmission(
          description: 'Fictional one-item request',
          needs: [lineA],
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
        profileHint: ownProfile,
      );
      expect(adapter.requests.last.body['needs'], [
        {'standardVersionId': 'version-a', 'quantity': 2.5},
      ]);
    },
  );

  test(
    'rejects incomplete, duplicate, invalid precision or too many lines before API call',
    () async {
      for (final invalid in [
        MultiNeedSubmission(
          description: 'Fictional',
          needs: [lineA],
          authorityConfirmed: true,
          sharingAgreed: false,
        ),
        MultiNeedSubmission(
          description: 'Fictional',
          needs: [lineA, lineA],
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
        MultiNeedSubmission(
          description: 'Fictional',
          needs: [lineA.copyWith(quantity: '0')],
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
        MultiNeedSubmission(
          description: 'Fictional',
          needs: [lineA.copyWith(quantity: '1.0001')],
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
        MultiNeedSubmission(
          description: '',
          needs: [lineA],
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
        MultiNeedSubmission(
          description: 'Fictional',
          needs: List.generate(
            51,
            (index) => NeedDraft(
              choice: CatalogChoice(
                categoryCode: 'CATEGORY',
                serviceName: 'Fictional service',
                standardName: 'Fictional standard',
                standardVersionId: 'version-$index',
                components: const [],
              ),
              quantity: '1',
            ),
          ),
          authorityConfirmed: true,
          sharingAgreed: true,
        ),
      ]) {
        await expectFailure(
          () => repository.submit(invalid),
          MultiNeedFailureType.invalidInput,
        );
      }
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'maps 409 stale, 403 denied, and 404 concealed profile without success',
    () async {
      for (final scenario in [
        (409, MultiNeedFailureType.staleCatalog),
        (403, MultiNeedFailureType.denied),
        (404, MultiNeedFailureType.profileUnavailable),
      ]) {
        adapter.respond = (request) => switch (request.path) {
          '/api/v1/auth/antiforgery' => response(200, {
            'requestToken': 'fictional-csrf',
            'headerName': 'X-CSRF-TOKEN',
          }),
          '/api/v1/requests' => response(scenario.$1, {}),
          _ => response(404, {}),
        };
        await expectFailure(
          () => repository.submit(submission, profileHint: ownProfile),
          scenario.$2,
        );
      }
    },
  );

  test(
    'treats a missing catalog route as unavailable rather than a profile error',
    () async {
      adapter.respond = (request) => response(404, {});
      await expectFailure(
        repository.loadCatalog,
        MultiNeedFailureType.unavailable,
      );
    },
  );

  test(
    'maps API unavailable and treats uncertain writes as unconfirmed without retry',
    () async {
      adapter.respond = (request) => response(503, {});
      await expectFailure(
        repository.loadCatalog,
        MultiNeedFailureType.unavailable,
      );

      adapter.requests.clear();
      adapter.respond = (request) {
        if (request.path == '/api/v1/auth/antiforgery') {
          return response(200, {
            'requestToken': 'fictional-csrf',
            'headerName': 'X-CSRF-TOKEN',
          });
        }
        if (request.path == '/api/v1/requests') {
          throw DioException.receiveTimeout(
            requestOptions: request,
            timeout: const Duration(seconds: 1),
          );
        }
        return response(404, {});
      };
      await expectFailure(
        () => repository.submit(submission, profileHint: ownProfile),
        MultiNeedFailureType.outcomeUnconfirmed,
      );
      expect(
        adapter.requests.where((r) => r.path == '/api/v1/requests'),
        hasLength(1),
      );
    },
  );

  test(
    'expired beneficiary session stops before catalog or submission traffic',
    () async {
      session.failure = SessionFailureType.sessionExpired;
      await expectFailure(
        repository.loadCatalog,
        MultiNeedFailureType.sessionExpired,
      );
      await expectFailure(
        () => repository.submit(submission),
        MultiNeedFailureType.sessionExpired,
      );
      expect(adapter.requests, isEmpty);
    },
  );
}

Future<void> expectFailure(
  Future<Object?> Function() action,
  MultiNeedFailureType type,
) async {
  try {
    await action();
    fail('Expected $type');
  } on MultiNeedFailure catch (error) {
    expect(error.type, type);
  }
}

const choiceA = CatalogChoice(
  categoryCode: 'FOOD',
  serviceName: 'Fictional food',
  standardName: 'Fictional household box',
  standardVersionId: 'version-a',
  components: [CatalogComponent(name: 'Rice', quantity: 2, unit: 'kg')],
);
const choiceB = CatalogChoice(
  categoryCode: 'HEALTH',
  serviceName: 'Fictional health',
  standardName: 'Fictional care pack',
  standardVersionId: 'version-b',
  components: [CatalogComponent(name: 'Soap', quantity: 1, unit: 'bar')],
);
const lineA = NeedDraft(choice: choiceA, quantity: '2.5');
const ownProfile = BeneficiaryProfileHint(
  accountId: 'fictional-user',
  beneficiaryId: 'fictional-beneficiary',
);
const submission = MultiNeedSubmission(
  description: 'Fictional household request',
  needs: [
    lineA,
    NeedDraft(choice: choiceB, quantity: '1'),
  ],
  authorityConfirmed: true,
  sharingAgreed: true,
);
const catalogJson = {
  'categoryId': 'category-a',
  'categoryCode': 'FOOD',
  'serviceVersionId': 'service-a',
  'serviceVersionNumber': 1,
  'serviceName': 'Fictional food',
  'unitStandardId': 'standard-a',
  'standardName': 'Fictional household box',
  'standardVersionId': 'version-a',
  'standardVersionNumber': 1,
  'effectiveAt': '2026-01-01T00:00:00Z',
  'components': [
    {'id': 'component-a', 'name': 'Rice', 'quantity': 2, 'unit': 'kg'},
  ],
};
const requestJson = {
  'id': 'fictional-request-id',
  'reference': 'REQ-FICTIONAL-42',
  'isMultiNeed': true,
  'description': 'Fictional household request',
  'status': 'Submitted',
  'createdAt': '2026-01-01T00:00:00Z',
  'needs': [
    {
      'id': 'need-a',
      'requestId': 'fictional-request-id',
      'standardVersionId': 'version-a',
      'standardVersionNumber': 1,
      'effectiveAt': '2026-01-01T00:00:00Z',
      'unitStandardId': 'standard-a',
      'standardName': 'Fictional household box',
      'serviceVersionId': 'service-a',
      'serviceVersionNumber': 1,
      'serviceName': 'Fictional food',
      'categoryId': 'category-a',
      'categoryCode': 'FOOD',
      'quantity': 2.5,
      'status': 'Submitted',
      'category': null,
      'serviceSubtype': null,
      'components': [],
    },
    {
      'id': 'need-b',
      'requestId': 'fictional-request-id',
      'standardVersionId': 'version-b',
      'standardVersionNumber': 1,
      'effectiveAt': '2026-01-01T00:00:00Z',
      'unitStandardId': 'standard-b',
      'standardName': 'Fictional care pack',
      'serviceVersionId': 'service-b',
      'serviceVersionNumber': 1,
      'serviceName': 'Fictional health',
      'categoryId': 'category-b',
      'categoryCode': 'HEALTH',
      'quantity': 1,
      'status': 'Submitted',
      'category': null,
      'serviceSubtype': null,
      'components': [],
    },
  ],
};

class DemoSession implements SessionRepository {
  SessionFailureType? failure;
  @override
  Future<SessionUser> currentUser() async {
    if (failure case final value?) throw SessionFailure(value);
    return const SessionUser(
      id: 'fictional-user',
      displayName: 'Demo Beneficiary',
      email: 'beneficiary@example.test',
      roles: ['Beneficiary'],
    );
  }

  @override
  Future<void> registerBeneficiary(Map<String, Object?> input) async {}
  @override
  Future<SessionUser> signIn(Map<String, Object?> credentials) => currentUser();
  @override
  Future<void> signOut() async {}
}

class ApiCall {
  const ApiCall(this.path, this.body, this.headers);
  final String path;
  final dynamic body;
  final Map<String, dynamic> headers;
}

class DemoAdapter implements HttpClientAdapter {
  final requests = <ApiCall>[];
  ResponseBody Function(RequestOptions)? respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final raw = options.data;
    requests.add(
      ApiCall(
        options.path,
        raw is String ? jsonDecode(raw) : raw,
        Map.of(options.headers),
      ),
    );
    return respond!(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody response(int status, Object data) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);
