import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/session_failure.dart';
import 'package:mobile/features/auth/domain/session_repository.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/requests/data/request_progress_remote_data_source.dart';
import 'package:mobile/features/requests/data/request_progress_repository_impl.dart';
import 'package:mobile/features/requests/domain/request_progress.dart';
import 'package:mobile/features/requests/domain/request_progress_failure.dart';

void main() {
  late Dio dio;
  late _Adapter adapter;
  late _Session session;
  late RequestProgressRepositoryImpl repository;

  setUp(() {
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;
    session = _Session();
    repository = RequestProgressRepositoryImpl(
      RequestProgressRemoteDataSource(dio),
      session,
    );
  });

  tearDown(() => dio.close(force: true));

  Future<void> expectFailure(RequestProgressFailureType expected) async {
    try {
      await repository.load('request-42');
      fail('Expected $expected');
    } on RequestProgressFailure catch (failure) {
      expect(failure.type, expected);
    }
  }

  test(
    'loads API progress and detail projections and orders history newest first',
    () async {
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/requests/request-42/progress' => _json(200, _progress),
        '/api/v1/requests/request-42' => _json(200, _request),
        _ => _json(404, {}),
      };

      final result = await repository.load('request-42');

      expect(adapter.paths, [
        '/api/v1/requests/request-42/progress',
        '/api/v1/requests/request-42',
      ]);
      expect(result.reference, 'REQ-2026-0042');
      expect(result.needs.single.acceptedQuantity, 1);
      expect(
        result.needs.single.assignments.single.reports.single.status,
        'Submitted',
      );
      expect(
        result.needs.single.assignments.single.reports.single.description,
        'Fictional participant report',
      );
      expect(
        result.needs.single.assignments.single.reports.single,
        isA<ParticipantReport>(),
      );
      expect(result.newestFirst.map((event) => event.action), [
        'Accepted',
        'Submitted',
      ]);
      expect(result.history.every((event) => event.reason == null), isTrue);
    },
  );

  test(
    'loads only the active need clarification note from its authorized history route',
    () async {
      final progress = Map<String, dynamic>.from(_progress)
        ..['needs'] = [
          {
            'needId': 'need-42',
            'service': 'Food support',
            'standard': 'Monthly basket',
            'requiredQuantity': 2,
            'status': 'Clarification',
            'assignedQuantity': 0,
            'acceptedQuantity': 0,
            'remainingQuantity': 2,
            'assignments': [],
          },
        ];
      adapter.respond = (request) => switch (request.path) {
        '/api/v1/requests/request-42/progress' => _json(200, progress),
        '/api/v1/requests/request-42' => _json(200, _multiNeedRequest),
        '/api/v1/requests/request-42/needs/need-42/history' => _json(200, [
          {
            'action': 'Submitted',
            'reason': null,
            'category': 'Goods',
            'serviceSubtype': 'Food',
            'occurredAt': '2026-11-18T12:00:00Z',
          },
          {
            'action': 'Clarification',
            'reason': 'Please clarify household size.',
            'category': 'Goods',
            'serviceSubtype': 'Food',
            'occurredAt': '2026-11-19T12:00:00Z',
          },
        ]),
        _ => _json(404, {}),
      };

      final result = await repository.load('request-42');

      expect(
        adapter.paths.last,
        '/api/v1/requests/request-42/needs/need-42/history',
      );
      expect(
        result.clarificationNotes['need-42'],
        'Please clarify household size.',
      );
    },
  );

  test(
    'responds to multi-need clarification using verified explanation/version fields',
    () async {
      adapter.respond = (_) => _json(204, null);
      final progress = RequestProgress.fromApi(_progress, _multiNeedRequest);

      await repository.respondToClarification(
        progress: progress,
        needId: 'need-42',
        response: ' Household size is four. ',
      );

      expect(adapter.lastMethod, 'POST');
      expect(
        adapter.paths.single,
        '/api/v1/requests/request-42/needs/need-42/clarifications',
      );
      expect(adapter.lastBody, {
        'explanation': 'Household size is four.',
        'version': 'fictional-version',
      });
    },
  );

  test(
    'responds to legacy single-need clarification with description/version',
    () async {
      adapter.respond = (_) => _json(204, null);
      final progress = RequestProgress.fromApi(_progress, _request);

      await repository.respondToClarification(
        progress: progress,
        needId: null,
        response: 'Updated details',
      );

      expect(adapter.lastMethod, 'PUT');
      expect(adapter.paths.single, '/api/v1/requests/request-42');
      expect(adapter.lastBody, {
        'description': 'Updated details',
        'version': 'fictional-version',
      });
    },
  );

  test(
    'maps unrelated record 404 separately from session expiry and service failure',
    () async {
      adapter.respond = (_) => _json(404, {});
      await expectFailure(RequestProgressFailureType.notAvailable);

      adapter.respond = (_) => _json(403, {});
      await expectFailure(RequestProgressFailureType.denied);

      adapter.respond = (_) => _json(401, {});
      session.failure = const SessionFailure(SessionFailureType.sessionExpired);
      await expectFailure(RequestProgressFailureType.sessionExpired);
      expect(session.currentCalls, 1);

      adapter.respond = (_) => _json(503, {});
      await expectFailure(RequestProgressFailureType.unavailable);
    },
  );

  test(
    'maps a stale clarification version without retrying the write',
    () async {
      adapter.respond = (_) => _json(409, {});
      final progress = RequestProgress.fromApi(_progress, _multiNeedRequest);

      try {
        await repository.respondToClarification(
          progress: progress,
          needId: 'need-42',
          response: 'Fictional response',
        );
        fail('Expected stale response');
      } on RequestProgressFailure catch (failure) {
        expect(failure.type, RequestProgressFailureType.stale);
      }
      expect(adapter.paths, [
        '/api/v1/requests/request-42/needs/need-42/clarifications',
      ]);
    },
  );

  test(
    'uncertain non-idempotent clarification write is reported without retry',
    () async {
      adapter.respond = (request) {
        if (request.method == 'POST') return _json(503, {});
        return _json(200, {});
      };
      final progress = RequestProgress.fromApi(_progress, _multiNeedRequest);

      try {
        await repository.respondToClarification(
          progress: progress,
          needId: 'need-42',
          response: 'Fictional response',
        );
        fail('Expected unconfirmed outcome');
      } on RequestProgressFailure catch (failure) {
        expect(failure.type, RequestProgressFailureType.outcomeUnconfirmed);
      }
      expect(adapter.paths, [
        '/api/v1/requests/request-42/needs/need-42/clarifications',
      ]);
    },
  );
}

const _request = <String, dynamic>{
  'id': 'request-42',
  'reference': 'REQ-2026-0042',
  'isMultiNeed': false,
  'description': 'Fictional food support',
  'status': 'Submitted',
  'createdAt': '2026-11-18T12:00:00Z',
  'version': 'fictional-version',
  'needs': [],
};

const _multiNeedRequest = <String, dynamic>{
  'id': 'request-42',
  'reference': 'REQ-2026-0042',
  'isMultiNeed': true,
  'description': 'Fictional family support',
  'status': 'Clarification',
  'createdAt': '2026-11-18T12:00:00Z',
  'version': 'fictional-version',
  'needs': [],
};

const _progress = <String, dynamic>{
  'id': 'request-42',
  'reference': 'REQ-2026-0042',
  'status': 'Submitted',
  'description': 'Fictional food support',
  'needs': [
    {
      'needId': null,
      'service': 'Food support',
      'standard': 'Monthly basket',
      'requiredQuantity': 2,
      'status': 'Submitted',
      'assignedQuantity': 2,
      'acceptedQuantity': 1,
      'remainingQuantity': 1,
      'assignments': [
        {
          'id': 'referral-42',
          'reference': 'REF-2026-0009',
          'scopeDescription': 'Fictional assigned portion',
          'assignedQuantity': 2,
          'acceptedQuantity': 1,
          'status': 'Open',
          'outcomes': [
            {
              'id': 'outcome-42',
              'reference': 'OUT-2026-0005',
              'reportedQuantity': 1,
              'description': 'Fictional participant report',
              'status': 'Submitted',
              'submittedAt': '2026-11-20T09:00:00Z',
              'evidence': [
                {'originalName': 'private.jpg', 'mediaType': 'image/jpeg'},
              ],
            },
          ],
        },
      ],
    },
  ],
  'history': [
    {
      'entityType': 'Request',
      'entityId': 'request-42',
      'action': 'Submitted',
      'occurredAt': '2026-11-18T12:00:00Z',
      'actorUserId': null,
      'reason': null,
    },
    {
      'entityType': 'Request',
      'entityId': 'request-42',
      'action': 'Accepted',
      'occurredAt': '2026-11-19T12:00:00Z',
      'actorUserId': null,
      'reason': null,
    },
  ],
};

class _Session implements SessionRepository {
  SessionFailure? failure;
  int currentCalls = 0;

  @override
  Future<SessionUser> currentUser() async {
    currentCalls++;
    if (failure case final error?) throw error;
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

class _Adapter implements HttpClientAdapter {
  final paths = <String>[];
  String? lastMethod;
  Object? lastBody;
  ResponseBody Function(RequestOptions)? respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    lastMethod = options.method;
    if (requestStream != null) {
      final bytes = await requestStream.fold<List<int>>(
        <int>[],
        (all, part) => all..addAll(part),
      );
      if (bytes.isNotEmpty) lastBody = jsonDecode(utf8.decode(bytes));
    }
    return respond?.call(options) ?? _json(200, {});
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object? data) => ResponseBody.fromString(
  data == null ? '' : jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);
