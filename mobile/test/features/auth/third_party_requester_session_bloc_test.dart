import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/application/third_party_requester_session_bloc.dart';
import 'package:mobile/features/auth/domain/session_failure.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/auth/domain/third_party_requester_registration.dart';
import 'package:mobile/features/auth/domain/third_party_requester_session_repository.dart';

void main() {
  late FakeRequesterSessionRepository repository;
  late ThirdPartyRequesterSessionBloc bloc;

  setUp(() {
    repository = FakeRequesterSessionRepository();
    bloc = ThirdPartyRequesterSessionBloc(repository);
  });

  tearDown(() => bloc.close());

  test(
    'registration creates account and remains signed out for separate login',
    () async {
      bloc.add(
        const RequesterRegistrationSubmitted(
          ThirdPartyRequesterRegistration(
            displayName: 'Fictional requester',
            email: 'requester@example.test',
            password: 'fictional-only-password',
          ),
        ),
      );
      final registered =
          await bloc.stream.firstWhere(
                (state) => state is RequesterAccountRegistered,
              )
              as RequesterAccountRegistered;

      expect(registered.account.accountId, 'account-id');
      expect(bloc.state, isNot(isA<RequesterSignedIn>()));
      expect(repository.signInCalls, 0);
    },
  );

  test('sign-in surfaces only server-verified requester session', () async {
    bloc.add(
      const RequesterSignInSubmitted(
        email: 'requester@example.test',
        password: 'not-retained',
      ),
    );
    final signedIn =
        await bloc.stream.firstWhere((state) => state is RequesterSignedIn)
            as RequesterSignedIn;

    expect(signedIn.user.isThirdPartyRequester, isTrue);
    expect(repository.signInCalls, 1);
  });

  test(
    'reports registration validation and API failures without fake account',
    () async {
      repository.registrationFailure = const SessionFailure(
        SessionFailureType.invalidRequest,
      );
      bloc.add(
        const RequesterRegistrationSubmitted(
          ThirdPartyRequesterRegistration(
            displayName: 'Fictional requester',
            email: 'requester@example.test',
            password: 'fictional-only-password',
          ),
        ),
      );
      final failed =
          await bloc.stream.firstWhere(
                (state) => state is RequesterSignedOut && state.failure != null,
              )
              as RequesterSignedOut;

      expect(failed.failure, SessionFailureType.invalidRequest);
      expect(bloc.state, isNot(isA<RequesterAccountRegistered>()));
    },
  );
}

class FakeRequesterSessionRepository
    implements ThirdPartyRequesterSessionRepository {
  int signInCalls = 0;
  SessionFailure? registrationFailure;

  @override
  Future<ThirdPartyRequesterAccount> register(
    ThirdPartyRequesterRegistration request,
  ) async {
    if (registrationFailure case final failure?) throw failure;
    return const ThirdPartyRequesterAccount(
      accountId: 'account-id',
      displayName: 'Fictional requester',
      email: 'requester@example.test',
    );
  }

  @override
  Future<SessionUser> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    return const SessionUser(
      id: 'account-id',
      displayName: 'Fictional requester',
      email: 'requester@example.test',
      roles: ['ThirdPartyRequester'],
    );
  }

  @override
  Future<SessionUser> currentUser() => signIn(email: '', password: '');

  @override
  Future<void> signOut() async {}
}
