import 'package:dio/dio.dart';
import '../../auth/domain/beneficiary_profile_hint.dart';
import '../../auth/domain/session_failure.dart';
import '../../auth/domain/session_repository.dart';
import '../domain/beneficiary_request.dart';
import '../domain/multi_need_request.dart';
import 'multi_need_remote_data_source.dart';

class MultiNeedRepositoryImpl implements MultiNeedRepository {
  MultiNeedRepositoryImpl(this._remote, this._session);
  final MultiNeedRemoteDataSource _remote;
  final SessionRepository _session;

  @override
  Future<List<CatalogChoice>> loadCatalog() async {
    try {
      await _session.currentUser();
      return await _remote.loadCatalog();
    } on SessionFailure catch (e) {
      throw MultiNeedFailure(_sessionType(e.type));
    } on DioException catch (e) {
      throw await _map(e, false);
    }
  }

  @override
  Future<BeneficiaryRequest> submit(
    MultiNeedSubmission submission, {
    BeneficiaryProfileHint? profileHint,
  }) async {
    _validate(submission);
    try {
      final user = await _session.currentUser();
      return await _remote.submit(user, submission, profileHint);
    } on MultiNeedFailure {
      rethrow;
    } on DioException catch (e) {
      throw await _map(e, e.requestOptions.path == '/api/v1/requests');
    } on SessionFailure catch (e) {
      throw MultiNeedFailure(_sessionType(e.type));
    }
  }

  void _validate(MultiNeedSubmission value) {
    final quantities = value.needs.map((x) => x.parsedQuantity).toList();
    if (value.description.trim().isEmpty ||
        value.description.trim().length > 4000 ||
        !value.authorityConfirmed ||
        !value.sharingAgreed ||
        value.needs.isEmpty ||
        value.needs.length > 50 ||
        quantities.any(
          (x) =>
              x == null ||
              x <= 0 ||
              x >= 1000000000000000 ||
              x * 1000 != (x * 1000).roundToDouble(),
        ) ||
        value.needs.map((x) => x.choice.standardVersionId).toSet().length !=
            value.needs.length) {
      throw const MultiNeedFailure(MultiNeedFailureType.invalidInput);
    }
  }

  Future<MultiNeedFailure> _map(DioException error, bool writeAttempted) async {
    final status = error.response?.statusCode;
    if (status == 401) {
      try {
        await _session.currentUser();
      } on SessionFailure {
        // SessionRepository clears rejected cookies when the session has expired.
      } catch (_) {
        // Preserve the original request outcome if session cleanup is unavailable.
      }
      return const MultiNeedFailure(MultiNeedFailureType.sessionExpired);
    }
    if (status == 403) {
      return const MultiNeedFailure(MultiNeedFailureType.denied);
    }
    if (status == 404) {
      final missingProfile =
          error.requestOptions.path == '/api/v1/beneficiaries' ||
          error.requestOptions.path == '/api/v1/requests';
      return MultiNeedFailure(
        missingProfile
            ? MultiNeedFailureType.profileUnavailable
            : MultiNeedFailureType.unavailable,
      );
    }
    if (status == 409) {
      return const MultiNeedFailure(MultiNeedFailureType.staleCatalog);
    }
    if (status == 400) {
      return const MultiNeedFailure(MultiNeedFailureType.invalidInput);
    }
    if (writeAttempted &&
        ((status != null && status >= 500) || _mayHaveReachedServer(error))) {
      return const MultiNeedFailure(MultiNeedFailureType.outcomeUnconfirmed);
    }
    return const MultiNeedFailure(MultiNeedFailureType.unavailable);
  }

  bool _mayHaveReachedServer(DioException e) => {
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.sendTimeout,
  }.contains(e.type);
  MultiNeedFailureType _sessionType(SessionFailureType type) => switch (type) {
    SessionFailureType.sessionExpired ||
    SessionFailureType.unauthenticated => MultiNeedFailureType.sessionExpired,
    SessionFailureType.denied => MultiNeedFailureType.denied,
    SessionFailureType.apiUnavailable => MultiNeedFailureType.unavailable,
    _ => MultiNeedFailureType.unexpected,
  };
}
