import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/core/network/dio_factory.dart';
import 'package:mobile/features/auth/data/beneficiary_registration_remote_data_source.dart';
import 'package:mobile/features/auth/data/beneficiary_registration_repository_impl.dart';
import 'package:mobile/features/auth/data/session_remote_data_source.dart';
import 'package:mobile/features/auth/data/session_repository_impl.dart';
import 'package:mobile/features/auth/data/third_party_requester_session_repository_impl.dart';
import 'package:mobile/features/auth/domain/beneficiary_profile_hint.dart';
import 'package:mobile/features/auth/domain/beneficiary_registration.dart';
import 'package:mobile/features/auth/domain/third_party_requester_registration.dart';
import 'package:mobile/features/requests/data/multi_need_remote_data_source.dart';
import 'package:mobile/features/requests/data/multi_need_repository_impl.dart';
import 'package:mobile/features/requests/data/request_progress_remote_data_source.dart';
import 'package:mobile/features/requests/data/request_progress_repository_impl.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';
import 'package:mobile/features/third_party_requester/data/third_party_requester_remote_data_source.dart';
import 'package:mobile/features/third_party_requester/data/third_party_requester_repository_impl.dart';
import 'package:mobile/features/third_party_requester/domain/requester_models.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Phase 2 beneficiary and requester use the isolated API', (
    _,
  ) async {
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    await _beneficiaryJourney(suffix);
    await _requesterJourney(suffix);
  });
}

const _password = 'FictionalSmoke#12345';

Future<void> _beneficiaryJourney(String suffix) async {
  final cookies = CookieJar();
  final dio = _isolatedClient(cookies);
  addTearDown(() => dio.close(force: true));
  final session = SessionRepositoryImpl(SessionRemoteDataSource(dio, cookies));
  final registration =
      await BeneficiaryRegistrationRepositoryImpl(
        BeneficiaryRegistrationRemoteDataSource(dio),
      ).register(
        BeneficiaryRegistrationRequest(
          displayName: 'Fictional beneficiary smoke',
          email: 'beneficiary-$suffix@example.test',
          password: _password,
          isFamily: false,
        ),
      );
  final user = await session.signIn({
    'email': registration.email,
    'password': _password,
  });
  expect(user.isBeneficiary, isTrue);

  final repository = MultiNeedRepositoryImpl(
    MultiNeedRemoteDataSource(dio),
    session,
  );
  final catalog = await repository.loadCatalog();
  expect(catalog, isNotEmpty, reason: 'Seed a published fictional standard.');
  final receipt = await repository.submit(
    MultiNeedSubmission(
      description: 'Fictional beneficiary release smoke',
      needs: [NeedDraft(choice: catalog.first, quantity: '1')],
      authorityConfirmed: true,
      sharingAgreed: true,
    ),
    profileHint: BeneficiaryProfileHint.fromRegistration(registration),
  );
  final progress = await RequestProgressRepositoryImpl(
    RequestProgressRemoteDataSource(dio),
    session,
  ).load(receipt.id);
  expect(progress.reference, receipt.reference);
  expect(progress.needs, isNotEmpty);
  expect(progress.history, isNotEmpty);
  await session.signOut();
}

Future<void> _requesterJourney(String suffix) async {
  final cookies = CookieJar();
  final dio = _isolatedClient(cookies);
  addTearDown(() => dio.close(force: true));
  final session = ThirdPartyRequesterSessionRepositoryImpl(
    SessionRemoteDataSource(dio, cookies),
  );
  final account = await session.register(
    ThirdPartyRequesterRegistration(
      displayName: 'Fictional requester smoke',
      email: 'requester-$suffix@example.test',
      password: _password,
    ),
  );
  final user = await session.signIn(email: account.email, password: _password);
  expect(user.isThirdPartyRequester, isTrue);
  final repository = ThirdPartyRequesterRepositoryImpl(
    ThirdPartyRequesterRemoteDataSource(dio),
    session,
  );
  expect((await repository.loadOwnRequests()).items, isEmpty);
  final catalog = await repository.loadCatalog();
  expect(catalog, isNotEmpty, reason: 'Seed a published fictional standard.');
  final receipt = await repository.submit(
    RequesterIntakeSubmission(
      displayName: 'Fictional person',
      isFamily: false,
      description: 'Fictional requester release smoke',
      authorityConfirmed: true,
      sharingAgreed: true,
      needs: [
        RequesterNeedSelection(
          standardVersionId: catalog.first.standardVersionId,
          quantity: 1,
        ),
      ],
    ),
    idempotencyKey: 'release-smoke-$suffix',
  );
  final page = await repository.loadOwnRequests();
  expect(page.items.map((item) => item.id), contains(receipt.id));
  final progress = await repository.loadProgress(receipt.id);
  expect(progress.request.reference, receipt.reference);
  expect(progress.needs, isNotEmpty);
  expect(progress.history, isNotEmpty);
  await session.signOut();
}

Dio _isolatedClient(CookieJar cookies) {
  const allowed = bool.fromEnvironment('ALLOW_DISPOSABLE_API_TESTS');
  const baseUrl = String.fromEnvironment('API_BASE_URL');
  const certificate = String.fromEnvironment('API_CERTIFICATE_BASE64');
  final uri = Uri.tryParse(baseUrl);
  if (!allowed ||
      uri == null ||
      uri.scheme != 'https' ||
      uri.host != 'localhost' ||
      uri.userInfo.isNotEmpty ||
      certificate.isEmpty) {
    throw StateError(
      'Use an explicitly approved disposable localhost HTTPS API.',
    );
  }
  final context = SecurityContext(withTrustedRoots: true)
    ..setTrustedCertificatesBytes(base64Decode(certificate));
  final dio = DioFactory.create(cookieJar: cookies);
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () => HttpClient(context: context),
  );
  return dio;
}
