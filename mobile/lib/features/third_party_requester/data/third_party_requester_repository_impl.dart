import 'package:dio/dio.dart';

import '../../auth/domain/session_failure.dart';
import '../../auth/domain/third_party_requester_session_repository.dart';
import '../../requests/domain/multi_need_request.dart';
import '../domain/requester_failure.dart';
import '../domain/requester_models.dart';
import '../domain/requester_repository.dart';
import 'third_party_requester_remote_data_source.dart';

class ThirdPartyRequesterRepositoryImpl
    implements ThirdPartyRequesterRepository {
  ThirdPartyRequesterRepositoryImpl(this._remote, this._session);

  final ThirdPartyRequesterRemoteDataSource _remote;
  final ThirdPartyRequesterSessionRepository _session;

  @override
  Future<List<CatalogChoice>> loadCatalog() =>
      _run(_remote.loadCatalog, isWrite: false);

  @override
  Future<RequesterReceipt> submit(
    RequesterIntakeSubmission submission, {
    required String idempotencyKey,
  }) {
    _validate(submission, idempotencyKey);
    return _run(
      () => _remote.submit(submission.toJson(), idempotencyKey),
      isWrite: true,
    );
  }

  @override
  Future<RequesterPage> loadOwnRequests({String? cursor, int limit = 25}) {
    if (limit < 1 || limit > 100) {
      throw const RequesterFailure(RequesterFailureType.invalidInput);
    }
    return _run(
      () => _remote.listOwnRequests(cursor: cursor, limit: limit),
      isWrite: false,
    );
  }

  @override
  Future<RequesterProgress> loadProgress(String requestId) =>
      _run(() => _remote.loadProgress(requestId), isWrite: false);

  @override
  Future<RequesterAttachment> uploadPriorHelpEvidence({
    required String requestId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
  }) => _run(() async {
    final progress = await _remote.loadProgress(requestId);
    if ((progress.priorHelp['priorHelpDescription'] as String?)
            ?.trim()
            .isNotEmpty !=
        true) {
      throw const RequesterFailure(RequesterFailureType.invalidInput);
    }
    return _remote.uploadPriorHelpEvidence(
      requestId: requestId,
      fileName: fileName,
      mediaType: mediaType,
      bytes: bytes,
    );
  }, isWrite: true);

  @override
  Future<RequesterAttachmentDownload> downloadPriorHelpEvidence(
    String requestId,
    String attachmentId,
  ) => _run(() async {
    final progress = await _remote.loadProgress(requestId);
    if (!progress.priorHelpFiles.any((file) => file.id == attachmentId)) {
      throw const RequesterFailure(RequesterFailureType.notFound);
    }
    return _remote.downloadEvidence(
      '/api/v1/prior-help-attachments',
      attachmentId,
    );
  }, isWrite: false);

  @override
  Future<RequesterAttachmentDownload> downloadClearedOutcomeEvidence(
    String requestId,
    String attachmentId,
  ) => _run(() async {
    final progress = await _remote.loadProgress(requestId);
    if (!progress.clearedFiles.any((file) => file.id == attachmentId)) {
      throw const RequesterFailure(RequesterFailureType.notFound);
    }
    return _remote.downloadEvidence('/api/v1/attachments', attachmentId);
  }, isWrite: false);

  @override
  Future<void> submitFeedback({
    required String requestId,
    required String outcomeId,
    required String choice,
    required String? reason,
    required String version,
  }) {
    if (choice != 'Confirmed' && choice != 'Disputed' ||
        choice == 'Disputed' && (reason?.trim().isEmpty ?? true)) {
      throw const RequesterFailure(RequesterFailureType.invalidInput);
    }
    return _run(
      () => _remote.submitFeedback(
        requestId: requestId,
        outcomeId: outcomeId,
        choice: choice,
        reason: reason,
        version: version,
      ),
      isWrite: true,
    );
  }

  Future<T> _run<T>(
    Future<T> Function() operation, {
    required bool isWrite,
  }) async {
    try {
      await _session.currentUser();
      return await operation();
    } on RequesterFailure {
      rethrow;
    } on SessionFailure catch (error) {
      throw RequesterFailure(_sessionFailure(error.type));
    } on DioException catch (error) {
      throw await _mapFailure(error, isWrite: isWrite);
    } on FormatException {
      throw const RequesterFailure(RequesterFailureType.unexpected);
    } on TypeError {
      throw const RequesterFailure(RequesterFailureType.unexpected);
    } catch (_) {
      throw const RequesterFailure(RequesterFailureType.unexpected);
    }
  }

  Future<RequesterFailure> _mapFailure(
    DioException error, {
    required bool isWrite,
  }) async {
    switch (error.response?.statusCode) {
      case 401:
        await _clearExpiredSession();
        return const RequesterFailure(RequesterFailureType.sessionExpired);
      case 403:
        return const RequesterFailure(RequesterFailureType.denied);
      case 404:
        return const RequesterFailure(RequesterFailureType.notFound);
      case 409:
        return const RequesterFailure(RequesterFailureType.conflict);
      case 400:
        return const RequesterFailure(RequesterFailureType.invalidInput);
    }
    if (_isUnavailable(error)) {
      return RequesterFailure(
        isWrite
            ? RequesterFailureType.outcomeUnconfirmed
            : RequesterFailureType.unavailable,
      );
    }
    return const RequesterFailure(RequesterFailureType.unexpected);
  }

  void _validate(RequesterIntakeSubmission value, String key) {
    final invalidQuantity = value.needs.any(
      (need) =>
          need.standardVersionId.trim().isEmpty ||
          need.quantity <= 0 ||
          need.quantity >= 1000000000000000 ||
          need.quantity * 1000 != (need.quantity * 1000).roundToDouble(),
    );
    if (key.trim().isEmpty ||
        key.length > 128 ||
        value.needs.map((need) => need.standardVersionId).toSet().length !=
            value.needs.length ||
        value.displayName.trim().isEmpty ||
        value.displayName.trim().length > 200 ||
        (value.contactDetails?.length ?? 0) > 500 ||
        value.description.trim().isEmpty ||
        value.description.trim().length > 4000 ||
        !value.authorityConfirmed ||
        !value.sharingAgreed ||
        value.needs.isEmpty ||
        value.needs.length > 50 ||
        invalidQuantity ||
        (value.priorHelpDescription?.length ?? 0) > 4000 ||
        (value.priorHelpQuantity != null &&
            (value.priorHelpQuantity! <= 0 ||
                value.priorHelpQuantity! >= 1000000000000000 ||
                value.priorHelpQuantity! * 1000 !=
                    (value.priorHelpQuantity! * 1000).roundToDouble())) ||
        ((value.priorHelpQuantity != null || value.priorHelpDate != null) &&
            (value.priorHelpDescription?.trim().isNotEmpty != true))) {
      throw const RequesterFailure(RequesterFailureType.invalidInput);
    }
  }

  Future<void> _clearExpiredSession() async {
    try {
      await _session.currentUser();
    } catch (_) {
      // Preserve the original 401 outcome if cleanup cannot reach the API.
    }
  }

  RequesterFailureType _sessionFailure(SessionFailureType type) =>
      switch (type) {
        SessionFailureType.sessionExpired ||
        SessionFailureType.unauthenticated =>
          RequesterFailureType.sessionExpired,
        SessionFailureType.denied => RequesterFailureType.denied,
        SessionFailureType.apiUnavailable => RequesterFailureType.unavailable,
        SessionFailureType.invalidCredentials ||
        SessionFailureType.invalidRequest => RequesterFailureType.invalidInput,
        SessionFailureType.unexpected => RequesterFailureType.unexpected,
      };

  bool _isUnavailable(DioException error) =>
      (error.response?.statusCode ?? 0) >= 500 ||
      {
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      }.contains(error.type);
}
