import 'package:dio/dio.dart';

import '../domain/request_progress.dart';

class RequestProgressRemoteDataSource {
  RequestProgressRemoteDataSource(this._dio);

  final Dio _dio;

  Future<RequestProgress> load(String requestId) async {
    final progressResponse = await _dio.get<Map<String, dynamic>>(
      '/api/v1/requests/$requestId/progress',
    );
    final requestResponse = await _dio.get<Map<String, dynamic>>(
      '/api/v1/requests/$requestId',
    );
    final progressJson = progressResponse.data;
    final requestJson = requestResponse.data;
    if (progressJson == null ||
        requestJson == null ||
        _sameId(progressJson['id'], requestId) == false ||
        _sameId(requestJson['id'], requestId) == false) {
      throw const FormatException('Request progress response did not match.');
    }
    final progress = RequestProgress.fromApi(progressJson, requestJson);
    final notes = await _currentClarificationNotes(progress);
    return progress.withClarificationNotes(notes);
  }

  Future<Map<String, String>> _currentClarificationNotes(
    RequestProgress progress,
  ) async {
    final current = progress.needs
        .where((need) => need.id != null && need.status == 'Clarification')
        .toList(growable: false);
    final notes = <String, String>{};
    for (final need in current) {
      final response = await _dio.get<List<dynamic>>(
        '/api/v1/requests/${progress.id}/needs/${need.id}/history',
      );
      final entries = (response.data ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(NeedClarificationHistory.fromApi);
      final latest = entries
          .where((entry) => entry.action == 'Clarification')
          .lastOrNull;
      final reason = latest?.reason?.trim();
      if (reason != null && reason.isNotEmpty) notes[need.id!] = reason;
    }
    return notes;
  }

  Future<void> respondToClarification({
    required RequestProgress progress,
    required String? needId,
    required String response,
  }) async {
    if (needId == null) {
      await _dio.put<void>(
        '/api/v1/requests/${progress.id}',
        data: {'description': response.trim(), 'version': progress.version},
      );
      return;
    }
    await _dio.post<void>(
      '/api/v1/requests/${progress.id}/needs/$needId/clarifications',
      data: {'explanation': response.trim(), 'version': progress.version},
    );
  }

  bool _sameId(Object? value, String expected) =>
      value is String && value.toLowerCase() == expected.toLowerCase();
}
