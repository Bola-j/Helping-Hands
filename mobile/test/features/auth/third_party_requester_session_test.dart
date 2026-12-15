import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/session_remote_data_source.dart';
import 'package:mobile/features/auth/data/third_party_requester_session_repository_impl.dart';
import 'package:mobile/features/auth/domain/session_failure.dart';
import 'package:mobile/features/auth/domain/third_party_requester_registration.dart';

void main() {
  late CookieJar cookieJar;
  late RequestAdapter adapter;
  late Dio dio;
  late ThirdPartyRequesterSessionRepositoryImpl repository;

  setUp(() {
    cookieJar = CookieJar();
    adapter = RequestAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(CookieManager(cookieJar));
    repository = ThirdPartyRequesterSessionRepositoryImpl(
      SessionRemoteDataSource(dio, cookieJar),
    );
  });

  tearDown(() => dio.close(force: true));

  test('registers through requester endpoint without auto-sign-in', () async {
    adapter.respond = (request) => request.path.endsWith('/antiforgery')
        ? jsonResponse(200, {
            'requestToken': 'fictional-token',
            'headerName': 'X-CSRF-TOKEN',
          })
        : jsonResponse(201, {
            'accountId': 'fictional-account',
            'displayName': 'Fictional requester',
            'email': 'requester@example.test',
          });

    final account = await repository.register(
      const ThirdPartyRequesterRegistration(
        displayName: ' Fictional requester ',
        email: ' requester@example.test ',
        password: 'Fictional-Password-123',
      ),
    );

    expect(account.accountId, 'fictional-account');
    expect(adapter.requests.map((request) => request.path), [
      '/api/v1/auth/antiforgery',
      '/api/v1/auth/register/requester',
      '/api/v1/auth/antiforgery',
    ]);
    expect(adapter.requests[1].headers['X-CSRF-TOKEN'], 'fictional-token');
    expect(adapter.requests[1].body, {
      'displayName': 'Fictional requester',
      'email': 'requester@example.test',
      'password': 'Fictional-Password-123',
    });
    expect(
      await cookieJar.loadForRequest(
        Uri.parse('https://api.example.test/api/v1/auth/me'),
      ),
      isNot(
        contains(
          predicate<Cookie>(
            (cookie) => cookie.name == '.AspNetCore.Identity.Application',
          ),
        ),
      ),
    );
  });

  test(
    'rejects a successful login for another role and clears that session',
    () async {
      adapter.respond = (request) {
        if (request.path.endsWith('/antiforgery')) {
          return jsonResponse(200, {
            'requestToken': 'fictional-token',
            'headerName': 'X-CSRF-TOKEN',
          });
        }
        if (request.path.endsWith('/login')) {
          return jsonResponse(
            204,
            null,
            cookies: [
              '.AspNetCore.Identity.Application=wrong-role-cookie; Path=/; Secure; HttpOnly',
            ],
          );
        }
        if (request.path.endsWith('/me')) {
          return jsonResponse(200, {
            'id': 'fictional-account',
            'displayName': 'Fictional beneficiary',
            'email': 'beneficiary@example.test',
            'roles': ['Beneficiary'],
          });
        }
        return jsonResponse(204, null);
      };

      await expectLater(
        repository.signIn(
          email: 'beneficiary@example.test',
          password: 'Fictional-Password-123',
        ),
        throwsA(
          isA<SessionFailure>().having(
            (failure) => failure.type,
            'type',
            SessionFailureType.denied,
          ),
        ),
      );
      expect(
        adapter.requests.any((request) => request.path.endsWith('/logout')),
        isTrue,
      );
      expect(
        await cookieJar.loadForRequest(
          Uri.parse('https://api.example.test/api/v1/auth/me'),
        ),
        isNot(
          contains(
            predicate<Cookie>(
              (cookie) => cookie.name == '.AspNetCore.Identity.Application',
            ),
          ),
        ),
      );
    },
  );

  test(
    'accepts only the server-confirmed third-party role after sign-in',
    () async {
      adapter.respond = (request) {
        if (request.path.endsWith('/antiforgery')) {
          return jsonResponse(200, {
            'requestToken': 'fictional-token',
            'headerName': 'X-CSRF-TOKEN',
          });
        }
        if (request.path.endsWith('/login')) return jsonResponse(204, null);
        if (request.path.endsWith('/me')) {
          return jsonResponse(200, {
            'id': 'fictional-requester-id',
            'displayName': 'Fictional requester',
            'email': 'requester@example.test',
            'roles': ['ThirdPartyRequester'],
          });
        }
        return jsonResponse(204, null);
      };

      final user = await repository.signIn(
        email: 'requester@example.test',
        password: 'Fictional-Password-123',
      );

      expect(user.isThirdPartyRequester, isTrue);
      expect(adapter.requests.map((request) => request.path), [
        '/api/v1/auth/antiforgery',
        '/api/v1/auth/login',
        '/api/v1/auth/antiforgery',
        '/api/v1/auth/me',
      ]);
    },
  );
}

ResponseBody jsonResponse(int status, Object? body, {List<String>? cookies}) =>
    ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...?(cookies == null ? null : {'set-cookie': cookies}),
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
    final request = RecordedRequest(
      options.path,
      Map.of(options.headers),
      content == null || content.isEmpty
          ? null
          : jsonDecode(utf8.decode(content)) as Map<String, dynamic>,
    );
    requests.add(request);
    return respond?.call(request) ?? jsonResponse(404, {});
  }

  @override
  void close({bool force = false}) {}
}

class RecordedRequest {
  const RecordedRequest(this.path, this.headers, this.body);

  final String path;
  final Map<String, dynamic> headers;
  final Map<String, dynamic>? body;
}
