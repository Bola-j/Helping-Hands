import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

abstract final class DioFactory {
  static Dio create({CookieJar? cookieJar}) {
    const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
    final apiBaseUrl = configuredBaseUrl.isEmpty
        ? 'https://localhost:8443'
        : configuredBaseUrl;
    final dio = Dio(
      BaseOptions(
        baseUrl: apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );
    dio.interceptors.add(CookieManager(cookieJar ?? CookieJar()));
    _addDebugSupport(dio);
    return dio;
  }

  /// Debug builds only. Adds failure logging and, when API_CERTIFICATE_BASE64
  /// is supplied, trusts that local API certificate as an extra anchor while
  /// keeping the system roots. TLS and hostname verification stay on.
  static void _addDebugSupport(Dio dio) {
    if (!kDebugMode) return;
    dio.interceptors.add(InterceptorsWrapper(onError: _logFailure));
    const encoded = String.fromEnvironment('API_CERTIFICATE_BASE64');
    if (encoded.isEmpty) return;
    final context = SecurityContext(withTrustedRoots: true)
      ..setTrustedCertificatesBytes(base64Decode(encoded));
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient(context: context),
    );
  }

  // Logs type, URL and status only: never headers, cookies, tokens or bodies.
  static void _logFailure(DioException error, ErrorInterceptorHandler handler) {
    debugPrint(
      'API FAIL: ${error.type.name} | ${error.requestOptions.method} '
      '${error.requestOptions.uri} | status=${error.response?.statusCode} '
      '| ${error.error}',
    );
    handler.next(error);
  }
}
