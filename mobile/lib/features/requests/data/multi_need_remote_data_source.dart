import 'package:dio/dio.dart';
import '../../auth/domain/beneficiary_profile_hint.dart';
import '../../auth/domain/session_user.dart';
import '../domain/beneficiary_request.dart';
import '../domain/multi_need_request.dart';

class MultiNeedRemoteDataSource {
  MultiNeedRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<CatalogChoice>> loadCatalog() async {
    final all = <CatalogChoice>[];
    String? cursor;
    do {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/catalog/current',
        queryParameters: {'limit': 100, ...?_cursorParameter(cursor)},
      );
      final body = response.data!;
      all.addAll(
        (body['items'] as List<dynamic>).whereType<Map<String, dynamic>>().map(
          CatalogChoice.fromJson,
        ),
      );
      cursor = body['nextCursor'] as String?;
    } while (cursor != null);
    return all;
  }

  Map<String, String>? _cursorParameter(String? cursor) =>
      cursor == null ? null : {'cursor': cursor};

  Future<BeneficiaryRequest> submit(
    SessionUser user,
    MultiNeedSubmission submission,
    BeneficiaryProfileHint? hint,
  ) async {
    final beneficiaryId = await _resolveBeneficiaryId(user, hint);
    final tokenResponse = await _dio.get<Map<String, dynamic>>(
      '/api/v1/auth/antiforgery',
    );
    final token = tokenResponse.data!;
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/requests',
      data: submission.toJson(beneficiaryId),
      options: Options(
        headers: {token['headerName'] as String: token['requestToken']},
      ),
    );
    return BeneficiaryRequest.fromJson(response.data!);
  }

  Future<String> _resolveBeneficiaryId(
    SessionUser user,
    BeneficiaryProfileHint? hint,
  ) async {
    if (hint?.belongsTo(user) == true) {
      return hint!.beneficiaryId;
    }
    final response = await _dio.get<List<dynamic>>('/api/v1/beneficiaries');
    final profiles = (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((item) => item['displayName'] == user.displayName)
        .toList();
    if (profiles.length != 1 || profiles.single['id'] is! String) {
      throw const MultiNeedFailure(MultiNeedFailureType.profileUnavailable);
    }
    return profiles.single['id'] as String;
  }
}

class MultiNeedTransportFailure implements Exception {
  const MultiNeedTransportFailure(this.error, {required this.writeAttempted});
  final DioException error;
  final bool writeAttempted;
}
