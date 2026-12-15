import 'package:dio/dio.dart';

import '../../requests/domain/multi_need_request.dart';
import '../domain/requester_models.dart';

class ThirdPartyRequesterRemoteDataSource {
  ThirdPartyRequesterRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<CatalogChoice>> loadCatalog() async {
    final items = <CatalogChoice>[];
    String? cursor;
    do {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/catalog/current',
        queryParameters: {'limit': 100, ...?_cursor(cursor)},
      );
      final body = response.data!;
      items.addAll(
        (body['items'] as List<dynamic>).whereType<Map<String, dynamic>>().map(
          CatalogChoice.fromJson,
        ),
      );
      cursor = body['nextCursor'] as String?;
    } while (cursor != null);
    return items;
  }

  Future<RequesterReceipt> submit(
    Map<String, Object?> body,
    String idempotencyKey,
  ) async {
    final token = await _requestToken();
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/requester/intakes',
      data: body,
      options: Options(
        headers: {
          token.headerName: token.value,
          'Idempotency-Key': idempotencyKey,
        },
      ),
    );
    return RequesterReceipt.fromJson(response.data!);
  }

  Future<RequesterPage> listOwnRequests({
    String? cursor,
    required int limit,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/requester/requests',
      queryParameters: {'limit': limit, ...?_cursor(cursor)},
    );
    final items = (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RequesterRequestSummary.fromJson)
        .toList(growable: false);
    return RequesterPage(
      items: items,
      nextCursor: response.headers.value('X-Next-Cursor'),
    );
  }

  Future<RequesterProgress> loadProgress(String requestId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/requester/requests/$requestId/progress',
    );
    final progress = RequesterProgress.fromJson(response.data!);
    if (!_sameId(progress.request.id, requestId)) {
      throw const FormatException('Requester response did not match request.');
    }
    return progress;
  }

  Future<RequesterAttachment> uploadPriorHelpEvidence({
    required String requestId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
  }) async {
    final token = await _requestToken();
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: DioMediaType.parse(mediaType),
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/requester/intakes/$requestId/prior-help-attachments',
      data: form,
      options: Options(headers: {token.headerName: token.value}),
    );
    return RequesterAttachment.fromJson(response.data!);
  }

  Future<RequesterAttachmentDownload> downloadEvidence(
    String path,
    String attachmentId,
  ) async {
    final response = await _dio.get<List<int>>(
      '$path/$attachmentId/content',
      options: Options(responseType: ResponseType.bytes),
    );
    return RequesterAttachmentDownload(
      bytes: response.data ?? const [],
      mediaType:
          response.headers.value(Headers.contentTypeHeader) ??
          'application/octet-stream',
      fileName:
          _fileName(response.headers.value('content-disposition')) ??
          'attachment-$attachmentId',
    );
  }

  Future<void> submitFeedback({
    required String requestId,
    required String outcomeId,
    required String choice,
    required String? reason,
    required String version,
  }) async {
    final token = await _requestToken();
    await _dio.post<void>(
      '/api/v1/requester/intakes/$requestId/outcomes/$outcomeId/feedback',
      data: {'choice': choice, 'reason': reason?.trim(), 'version': version},
      options: Options(headers: {token.headerName: token.value}),
    );
  }

  Future<_RequestToken> _requestToken() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/auth/antiforgery',
    );
    final data = response.data!;
    return _RequestToken(
      data['headerName'] as String,
      data['requestToken'] as String,
    );
  }

  Map<String, String>? _cursor(String? value) =>
      value == null ? null : {'cursor': value};

  bool _sameId(String actual, String expected) =>
      actual.toLowerCase() == expected.toLowerCase();

  String? _fileName(String? header) {
    if (header == null) return null;
    final match = RegExp(
      r'''filename\*?=(?:UTF-8''|\")?([^\";]+)''',
    ).firstMatch(header);
    return match?.group(1)?.trim();
  }
}

class _RequestToken {
  const _RequestToken(this.headerName, this.value);

  final String headerName;
  final String value;
}
