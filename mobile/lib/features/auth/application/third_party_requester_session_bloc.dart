import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/session_failure.dart';
import '../domain/session_user.dart';
import '../domain/third_party_requester_registration.dart';
import '../domain/third_party_requester_session_repository.dart';

sealed class ThirdPartyRequesterSessionEvent {
  const ThirdPartyRequesterSessionEvent();
}

final class RequesterRegistrationSubmitted
    extends ThirdPartyRequesterSessionEvent {
  const RequesterRegistrationSubmitted(this.request);

  final ThirdPartyRequesterRegistration request;
}

final class RequesterSignInSubmitted extends ThirdPartyRequesterSessionEvent {
  const RequesterSignInSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

final class RequesterSignOutRequested extends ThirdPartyRequesterSessionEvent {
  const RequesterSignOutRequested();
}

sealed class ThirdPartyRequesterSessionState {
  const ThirdPartyRequesterSessionState();
}

final class RequesterSignedOut extends ThirdPartyRequesterSessionState {
  const RequesterSignedOut({this.failure});

  final SessionFailureType? failure;
}

final class RequesterAccountSubmitting extends ThirdPartyRequesterSessionState {
  const RequesterAccountSubmitting();
}

final class RequesterAccountRegistered extends ThirdPartyRequesterSessionState {
  const RequesterAccountRegistered(this.account);

  final ThirdPartyRequesterAccount account;
}

final class RequesterSigningIn extends ThirdPartyRequesterSessionState {
  const RequesterSigningIn();
}

final class RequesterSignedIn extends ThirdPartyRequesterSessionState {
  const RequesterSignedIn(this.user);

  final SessionUser user;
}

final class RequesterSigningOut extends ThirdPartyRequesterSessionState {
  const RequesterSigningOut();
}

class ThirdPartyRequesterSessionBloc
    extends
        Bloc<ThirdPartyRequesterSessionEvent, ThirdPartyRequesterSessionState> {
  ThirdPartyRequesterSessionBloc(this._repository)
    : super(const RequesterSignedOut()) {
    on<RequesterRegistrationSubmitted>(_register);
    on<RequesterSignInSubmitted>(_signIn);
    on<RequesterSignOutRequested>(_signOut);
  }

  final ThirdPartyRequesterSessionRepository _repository;

  Future<void> _register(
    RequesterRegistrationSubmitted event,
    Emitter<ThirdPartyRequesterSessionState> emit,
  ) async {
    emit(const RequesterAccountSubmitting());
    try {
      final account = await _repository.register(event.request);
      emit(RequesterAccountRegistered(account));
    } on SessionFailure catch (failure) {
      emit(RequesterSignedOut(failure: failure.type));
    } catch (_) {
      emit(const RequesterSignedOut(failure: SessionFailureType.unexpected));
    }
  }

  Future<void> _signIn(
    RequesterSignInSubmitted event,
    Emitter<ThirdPartyRequesterSessionState> emit,
  ) async {
    emit(const RequesterSigningIn());
    try {
      final user = await _repository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(RequesterSignedIn(user));
    } on SessionFailure catch (failure) {
      emit(RequesterSignedOut(failure: failure.type));
    } catch (_) {
      emit(const RequesterSignedOut(failure: SessionFailureType.unexpected));
    }
  }

  Future<void> _signOut(
    RequesterSignOutRequested event,
    Emitter<ThirdPartyRequesterSessionState> emit,
  ) async {
    if (state is! RequesterSignedIn) return;
    emit(const RequesterSigningOut());
    try {
      await _repository.signOut();
      emit(const RequesterSignedOut());
    } on SessionFailure catch (failure) {
      emit(RequesterSignedOut(failure: failure.type));
    } catch (_) {
      emit(const RequesterSignedOut(failure: SessionFailureType.unexpected));
    }
  }
}
