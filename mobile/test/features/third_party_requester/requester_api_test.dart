import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/session_failure.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/auth/domain/third_party_requester_registration.dart';
import 'package:mobile/features/auth/domain/third_party_requester_session_repository.dart';
import 'package:mobile/features/third_party_requester/data/third_party_requester_remote_data_source.dart';
import 'package:mobile/features/third_party_requester/data/third_party_requester_repository_impl.dart';
import 'package:mobile/features/third_party_requester/domain/requester_failure.dart';
import 'package:mobile/features/third_party_requester/domain/requester_models.dart';

void main() {
  late Dio dio;
  late RequestAdapter adapter;
  late FakeRequesterSession session;
  late ThirdPartyRequesterRepositoryImpl repository;

  setUp(() {
    adapter = RequestAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;
    session = FakeRequesterSession();
    repository = ThirdPartyRequesterRepositoryImpl(
      ThirdPartyRequesterRemoteDataSource(dio),
      session,
    );
  });

  tearDown(() => dio.close(force: true));

  test(
    'submits the requester DTO, confirmations, token and stable key',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/auth/antiforgery' => jsonResponse(200, {
          'requestToken': 'fictional-token',
          'headerName': 'X-CSRF-TOKEN',
        }),
        '/api/v1/requester/intakes' => jsonResponse(201, {
          'id': 'fictional-request-id',
          'reference': 'REQ-FICTIONAL-18',
        }),
        _ => jsonResponse(404, {}),
      };

      final receipt = await repository.submit(
        submission,
        idempotencyKey: 'fictional-idempotency-key',
      );

      final post = adapter.requests.last;
      expect(post.path, '/api/v1/requester/intakes');
      expect(post.headers['X-CSRF-TOKEN'], 'fictional-token');
      expect(post.headers['Idempotency-Key'], 'fictional-idempotency-key');
      expect(post.body, {
        'displayName': 'Fictional case',
        'contactDetails': null,
        'isFamily': false,
        'description': 'Fictional need details',
        'authorityConfirmed': true,
        'sharingAgreed': true,
        'needs': [
          {'standardVersionId': 'standard-version-a', 'quantity': 2},
        ],
        'priorHelpDescription': 'Fictional prior help',
        'priorHelpQuantity': 1,
        'priorHelpDate': '2026-01-02',
      });
      expect(post.body, isNot(contains('beneficiaryId')));
      expect(receipt.reference, 'REQ-FICTIONAL-18');
    },
  );

  test(
    'loads the current catalog and parses the API standard version',
    () async {
      adapter.respond = (request) => jsonResponse(200, {
        'items': [
          {
            'categoryCode': 'FOOD',
            'serviceName': 'Fictional food support',
            'standardName': 'Fictional household kit',
            'standardVersionId': 'standard-version-a',
            'components': [],
          },
        ],
        'nextCursor': null,
      });

      final catalog = await repository.loadCatalog();

      expect(catalog.single.standardVersionId, 'standard-version-a');
      expect(adapter.requests.single.path, '/api/v1/catalog/current');
      expect(adapter.requests.single.query, {'limit': 100});
    },
  );

  test(
    'blocks missing confirmations and invalid input before network traffic',
    () async {
      final invalid = RequesterIntakeSubmission(
        displayName: 'Fictional case',
        isFamily: false,
        description: 'Fictional need',
        authorityConfirmed: false,
        sharingAgreed: true,
        needs: const [
          RequesterNeedSelection(standardVersionId: 'v1', quantity: 1),
        ],
      );
      await expectRequesterFailure(
        () => repository.submit(invalid, idempotencyKey: 'key'),
        RequesterFailureType.invalidInput,
      );
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'loads own request page and requester-safe progress projection',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/requester/requests' => jsonResponse(
          200,
          [
            {
              'id': 'request-1',
              'reference': 'REQ-FICTIONAL-18',
              'status': 'Submitted',
              'version': 'version-1',
              'createdAt': '2026-01-02T03:04:05Z',
            },
          ],
          headers: {
            'X-Next-Cursor': ['next-page'],
          },
        ),
        '/api/v1/requester/requests/request-1/progress' => jsonResponse(
          200,
          progressJson,
        ),
        _ => jsonResponse(404, {}),
      };

      final page = await repository.loadOwnRequests(limit: 25);
      final progress = await repository.loadProgress('request-1');

      expect(page.items.single.reference, 'REQ-FICTIONAL-18');
      expect(page.nextCursor, 'next-page');
      expect(progress.request.id, 'request-1');
      expect(progress.needs.single.standardName, 'Fictional household kit');
      expect(
        progress.reports.single.organization,
        'Fictional approved charity',
      );
      expect(progress.clearedFiles.single.id, 'cleared-file');
      expect(progress.history.single.action, 'Submitted');
    },
  );

  test(
    'does not download evidence absent from the own-request projection',
    () async {
      adapter.respond = (request) => request.path.endsWith('/progress')
          ? jsonResponse(200, progressJson)
          : jsonResponse(200, {'unexpected': true});

      await expectRequesterFailure(
        () => repository.downloadClearedOutcomeEvidence(
          'request-1',
          'unrelated-file',
        ),
        RequesterFailureType.notFound,
      );
      expect(
        adapter.requests.any(
          (request) => request.path.contains('/attachments/'),
        ),
        isFalse,
      );
    },
  );

  test(
    'uses API authorization for visible cleared evidence download',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/requester/requests/request-1/progress' => jsonResponse(
          200,
          progressJson,
        ),
        '/api/v1/attachments/cleared-file/content' => ResponseBody.fromBytes(
          [1, 2, 3],
          200,
          headers: {
            Headers.contentTypeHeader: ['application/pdf'],
            'content-disposition': ['attachment; filename="fictional.pdf"'],
          },
        ),
        _ => jsonResponse(404, {}),
      };

      final file = await repository.downloadClearedOutcomeEvidence(
        'request-1',
        'cleared-file',
      );
      expect(file.bytes, [1, 2, 3]);
      expect(file.mediaType, 'application/pdf');
      expect(file.fileName, 'fictional.pdf');
    },
  );

  test(
    'uploads prior-help evidence only after the own record confirms prior help',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/requester/requests/request-1/progress' => jsonResponse(
          200,
          progressJson,
        ),
        '/api/v1/auth/antiforgery' => jsonResponse(200, {
          'requestToken': 'fictional-token',
          'headerName': 'X-CSRF-TOKEN',
        }),
        '/api/v1/requester/intakes/request-1/prior-help-attachments' =>
          jsonResponse(201, {
            'id': 'prior-help-file',
            'originalName': 'fictional.pdf',
            'mediaType': 'application/pdf',
            'sizeBytes': 3,
          }),
        _ => jsonResponse(404, {}),
      };

      final attachment = await repository.uploadPriorHelpEvidence(
        requestId: 'request-1',
        fileName: 'fictional.pdf',
        mediaType: 'application/pdf',
        bytes: [1, 2, 3],
      );

      final upload = adapter.requests.last;
      expect(
        upload.path,
        '/api/v1/requester/intakes/request-1/prior-help-attachments',
      );
      expect(upload.headers['X-CSRF-TOKEN'], 'fictional-token');
      expect(attachment.id, 'prior-help-file');
    },
  );

  test(
    'posts requester confirmation or dispute with current version and CSRF',
    () async {
      adapter.respond = (request) => request.path.endsWith('/antiforgery')
          ? jsonResponse(200, {
              'requestToken': 'fictional-token',
              'headerName': 'X-CSRF-TOKEN',
            })
          : jsonResponse(201, {'id': 'feedback-1', 'version': 'next-version'});

      await repository.submitFeedback(
        requestId: 'request-1',
        outcomeId: 'outcome-1',
        choice: 'Disputed',
        reason: 'Fictional disagreement',
        version: 'current-version',
      );

      final post = adapter.requests.last;
      expect(
        post.path,
        '/api/v1/requester/intakes/request-1/outcomes/outcome-1/feedback',
      );
      expect(post.headers['X-CSRF-TOKEN'], 'fictional-token');
      expect(post.body, {
        'choice': 'Disputed',
        'reason': 'Fictional disagreement',
        'version': 'current-version',
      });
    },
  );

  test(
    'maps expiry, denial, unrelated request, conflict and outage distinctly',
    () async {
      for (final scenario in [
        (401, RequesterFailureType.sessionExpired),
        (403, RequesterFailureType.denied),
        (404, RequesterFailureType.notFound),
        (409, RequesterFailureType.conflict),
        (503, RequesterFailureType.unavailable),
      ]) {
        adapter.respond = (request) =>
            request.path.contains('/requester/requests')
            ? jsonResponse(scenario.$1, {})
            : jsonResponse(200, {});
        session.expireOnCall = scenario.$1 == 401 ? 2 : null;
        await expectRequesterFailure(
          () => repository.loadOwnRequests(),
          scenario.$2,
        );
        adapter.requests.clear();
        session.calls = 0;
      }
    },
  );

  test(
    'does not automatically repeat a write when its outcome is uncertain',
    () async {
      adapter.respond = (request) => request.path.endsWith('/antiforgery')
          ? jsonResponse(200, {
              'requestToken': 'fictional-token',
              'headerName': 'X-CSRF-TOKEN',
            })
          : ResponseBody.fromString(
              '',
              503,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );

      await expectRequesterFailure(
        () => repository.submit(submission, idempotencyKey: 'same-key'),
        RequesterFailureType.outcomeUnconfirmed,
      );
      expect(
        adapter.requests.where(
          (request) => request.path == '/api/v1/requester/intakes',
        ),
        hasLength(1),
      );
    },
  );
}

final submission = RequesterIntakeSubmission(
  displayName: 'Fictional case',
  isFamily: false,
  description: 'Fictional need details',
  authorityConfirmed: true,
  sharingAgreed: true,
  needs: [
    RequesterNeedSelection(
      standardVersionId: 'standard-version-a',
      quantity: 2,
    ),
  ],
  priorHelpDescription: 'Fictional prior help',
  priorHelpQuantity: 1,
  priorHelpDate: DateTime(2026, 1, 2),
);

final progressJson = <String, dynamic>{
  'request': {
    'id': 'request-1',
    'reference': 'REQ-FICTIONAL-18',
    'status': 'Submitted',
    'description': 'Fictional need details',
    'version': 'version-1',
  },
  'needs': [
    {
      'id': 'need-1',
      'serviceName': 'Fictional food support',
      'standardName': 'Fictional household kit',
      'quantity': 2,
      'status': 'Submitted',
    },
  ],
  'priorHelp': {'priorHelpDescription': 'Fictional prior help'},
  'priorHelpFiles': [],
  'reports': [
    {
      'id': 'outcome-1',
      'reference': 'OUT-FICTIONAL-01',
      'description': 'Fictional participant report',
      'reportedQuantity': 1,
      'status': 'Accepted',
      'needId': 'need-1',
      'organization': 'Fictional approved charity',
      'hasOpenDispute': false,
    },
  ],
  'files': [
    {
      'id': 'cleared-file',
      'outcomeId': 'outcome-1',
      'originalName': 'fictional.pdf',
      'mediaType': 'application/pdf',
      'sizeBytes': 3,
    },
  ],
  'feedback': [],
  'history': [
    {'action': 'Submitted', 'occurredAt': '2026-01-02T03:04:05Z'},
  ],
};

Future<void> expectRequesterFailure(
  Future<Object?> Function() operation,
  RequesterFailureType type,
) async {
  await expectLater(
    Future<Object?>.sync(operation),
    throwsA(
      isA<RequesterFailure>().having((failure) => failure.type, 'type', type),
    ),
  );
}

ResponseBody jsonResponse(
  int status,
  Object body, {
  Map<String, List<String>>? headers,
}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    ...?headers,
  },
);

class RequestAdapter implements HttpClientAdapter {
  final requests = <RecordedRequest>[];
  ResponseBody Function(RecordedRequest request)? respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final content = requestStream == null
        ? null
        : await requestStream.fold<List<int>>(
            <int>[],
            (all, next) => all..addAll(next),
          );
    Map<String, dynamic>? body;
    if (content != null &&
        content.isNotEmpty &&
        options.contentType?.contains('json') == true) {
      body = jsonDecode(utf8.decode(content)) as Map<String, dynamic>;
    }
    final request = RecordedRequest(
      options.path,
      Map.of(options.headers),
      Map.of(options.queryParameters),
      body,
    );
    requests.add(request);
    return respond?.call(request) ?? jsonResponse(404, {});
  }

  @override
  void close({bool force = false}) {}
}

class RecordedRequest {
  const RecordedRequest(this.path, this.headers, this.query, this.body);

  final String path;
  final Map<String, dynamic> headers;
  final Map<String, dynamic> query;
  final Map<String, dynamic>? body;
}

class FakeRequesterSession implements ThirdPartyRequesterSessionRepository {
  int calls = 0;
  int? expireOnCall;

  @override
  Future<SessionUser> currentUser() async {
    calls++;
    if (expireOnCall == calls) {
      throw const SessionFailure(SessionFailureType.sessionExpired);
    }
    return const SessionUser(
      id: 'fictional-requester-id',
      displayName: 'Fictional requester',
      email: 'requester@example.test',
      roles: ['ThirdPartyRequester'],
    );
  }

  @override
  Future<ThirdPartyRequesterAccount> register(
    ThirdPartyRequesterRegistration request,
  ) => throw UnimplementedError();

  @override
  Future<SessionUser> signIn({
    required String email,
    required String password,
  }) => currentUser();

  @override
  Future<void> signOut() async {}
}
