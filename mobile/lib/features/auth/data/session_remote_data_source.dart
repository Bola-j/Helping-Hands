import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';

class SessionRemoteDataSource {
  SessionRemoteDataSource(this._dio, this._cookieJar);

  final Dio _dio;
  final CookieJar _cookieJar;
  String? _requestToken;

  Future<void> registerBeneficiary(Map<String, Object?> input) async {
    await _post('/api/v1/auth/register/beneficiary', input);
    await _refreshRequestToken();
  }

  Future<Map<String, dynamic>> registerThirdPartyRequester(
    Map<String, Object?> input,
  ) async {
    final token = await _ensureRequestToken();
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/register/requester',
      data: input,
      options: Options(headers: {'X-CSRF-TOKEN': token}),
    );
    await _refreshRequestToken();
    return response.data!;
  }

  Future<void> signIn(Map<String, Object?> credentials) async {
    await _post('/api/v1/auth/login', credentials);
    await _refreshRequestToken();
  }

  Future<Map<String, dynamic>> currentUser() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/auth/me');
    return response.data!;
  }

  Future<void> signOut() async {
    try {
      await _post('/api/v1/auth/logout', const {});
    } finally {
      _requestToken = null;
      await _cookieJar.deleteAll();
    }
    await _refreshRequestToken();
  }

  Future<void> _post(String path, Map<String, Object?> body) async {
    final token = await _ensureRequestToken();
    await _dio.post<void>(
      path,
      data: body,
      options: Options(headers: {'X-CSRF-TOKEN': token}),
    );
  }

  Future<String> _ensureRequestToken() async {
    if (_requestToken case final token?) return token;
    return _refreshRequestToken();
  }

  Future<String> _refreshRequestToken() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/auth/antiforgery',
    );
    final data = response.data!;
    _requestToken = data['requestToken'] as String;
    return _requestToken!;
  }
}
