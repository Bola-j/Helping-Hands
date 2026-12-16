import 'session_user.dart';
import 'third_party_requester_registration.dart';

abstract interface class ThirdPartyRequesterSessionRepository {
  Future<ThirdPartyRequesterAccount> register(
    ThirdPartyRequesterRegistration request,
  );

  Future<SessionUser> signIn({required String email, required String password});

  Future<SessionUser> currentUser();

  Future<void> signOut();
}
