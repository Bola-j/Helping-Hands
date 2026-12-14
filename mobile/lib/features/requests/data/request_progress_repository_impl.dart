import 'package:dio/dio.dart';

import '../../auth/domain/session_failure.dart';
import '../../auth/domain/session_repository.dart';
import '../domain/request_progress.dart';
import '../domain/request_progress_failure.dart';
import '../domain/request_progress_repository.dart';
import 'request_progress_remote_data_source.dart';

class RequestProgressRepositoryImpl implements RequestProgressRepository {
  RequestProgressRepositoryImpl(this._remote, this._session);

  final RequestProgressRemoteDataSource _remote;
  final SessionRepository _session;

  @override
  Future<RequestProgress> load(String requestId) async {
    try {
      return await _remote.load(requestId);
    } on DioException catch (error) {
      throw await _mapFailure(error, isWrite: false);
    }
  }

  @override
  Future<void> respondToClarification({
    required RequestProgress progress,
    required String? needId,
    required String response,
  }) async {
    try {
      await _remote.respondToClarification(
        progress: progress,
        needId: needId,
        response: response,
      );
    } on DioException catch (error) {
      throw await _mapFailure(error, isWrite: true);
    }
  }

  Future<RequestProgressFailure> _mapFailure(
    DioException error, {
    required bool isWrite,
  }) async {
    final status = error.response?.statusCode;
    if (status == 401) {
      await _clearExpiredSession();
      return const RequestProgressFailure(
        RequestProgressFailureType.sessionExpired,
      );
    }
    if (status == 403) {
      return const RequestProgressFailure(RequestProgressFailureType.denied);
    }
    if (status == 404) {
      return const RequestProgressFailure(
        RequestProgressFailureType.notAvailable,
      );
    }
    if (status == 409) {
      return const RequestProgressFailure(RequestProgressFailureType.stale);
    }
    if (status == 400) {
      return const RequestProgressFailure(RequestProgressFailureType.invalid);
    }
    if (_isUnavailable(error)) {
      return RequestProgressFailure(
        isWrite
            ? RequestProgressFailureType.outcomeUnconfirmed
            : RequestProgressFailureType.unavailable,
      );
    }
    return const RequestProgressFailure(RequestProgressFailureType.unexpected);
  }

  Future<void> _clearExpiredSession() async {
    try {
      await _session.currentUser();
    } on SessionFailure catch (failure) {
      if (failure.type == SessionFailureType.sessionExpired ||
          failure.type == SessionFailureType.unauthenticated) {
        return;
      }
    } catch (_) {
      // Keep the expiry state if session cleanup cannot reach the API.
    }
  }

  bool _isUnavailable(DioException error) {
    final status = error.response?.statusCode;
    return (status != null && status >= 500) ||
        error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout;
  }
}
