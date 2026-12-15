import 'package:dio/dio.dart';

import '../domain/session_failure.dart';
import '../domain/session_user.dart';
import '../domain/third_party_requester_registration.dart';
import '../domain/third_party_requester_session_repository.dart';
import 'session_remote_data_source.dart';

class ThirdPartyRequesterSessionRepositoryImpl
    implements ThirdPartyRequesterSessionRepository {
  ThirdPartyRequesterSessionRepositoryImpl(this._remote);

  final SessionRemoteDataSource _remote;
  bool _authenticated = false;

  @override
  Future<ThirdPartyRequesterAccount> register(
    ThirdPartyRequesterRegistration request,
  ) async {
    try {
      final body = await _remote.registerThirdPartyRequester(request.toJson());
      return ThirdPartyRequesterAccount.fromJson(body);
    } on DioException catch (error) {
      throw SessionFailure(_mapFailure(error, wasAuthenticated: false));
    } on TypeError {
      throw const SessionFailure(SessionFailureType.unexpected);
    }
  }

  @override
  Future<SessionUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _remote.signIn({'email': email.trim(), 'password': password});
    } on DioException catch (error) {
      throw SessionFailure(_mapFailure(error, wasAuthenticated: false));
    }
    _authenticated = true;
    try {
      return await _verifiedCurrentUser();
    } on SessionFailure {
      await _clearRejectedSession();
      rethrow;
    } on DioException catch (error) {
      final failure = _mapFailure(error, wasAuthenticated: true);
      await _clearRejectedSession();
      throw SessionFailure(failure);
    } on TypeError {
      await _clearRejectedSession();
      throw const SessionFailure(SessionFailureType.unexpected);
    }
  }

  @override
  Future<SessionUser> currentUser() async {
    try {
      return await _verifiedCurrentUser();
    } on SessionFailure catch (failure) {
      if (failure.type == SessionFailureType.denied) {
        await _clearRejectedSession();
      }
      rethrow;
    } on DioException catch (error) {
      final failure = _mapFailure(error, wasAuthenticated: _authenticated);
      if (failure == SessionFailureType.sessionExpired ||
          failure == SessionFailureType.denied) {
        await _clearRejectedSession();
      }
      throw SessionFailure(failure);
    } on TypeError {
      await _clearRejectedSession();
      throw const SessionFailure(SessionFailureType.unexpected);
    }
  }

  Future<SessionUser> _verifiedCurrentUser() async {
    final user = SessionUser.fromJson(await _remote.currentUser());
    if (!user.isThirdPartyRequester) {
      throw const SessionFailure(SessionFailureType.denied);
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    try {
      await _remote.signOut();
    } on DioException catch (error) {
      throw SessionFailure(_mapFailure(error, wasAuthenticated: true));
    } finally {
      _authenticated = false;
    }
  }

  Future<void> _clearRejectedSession() async {
    _authenticated = false;
    try {
      await _remote.signOut();
    } catch (_) {
      // A rejected role must not remain an authenticated app state.
    }
  }

  SessionFailureType _mapFailure(
    DioException error, {
    required bool wasAuthenticated,
  }) => switch (error.response?.statusCode) {
    401 =>
      wasAuthenticated
          ? SessionFailureType.sessionExpired
          : SessionFailureType.invalidCredentials,
    403 => SessionFailureType.denied,
    400 => SessionFailureType.invalidRequest,
    final status? when status >= 500 => SessionFailureType.apiUnavailable,
    _ when _isConnectionFailure(error) => SessionFailureType.apiUnavailable,
    _ => SessionFailureType.unexpected,
  };

  bool _isConnectionFailure(DioException error) => switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => true,
    _ => false,
  };
}
