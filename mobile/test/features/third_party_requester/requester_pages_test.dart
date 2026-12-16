import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/application/third_party_requester_session_bloc.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/auth/domain/third_party_requester_registration.dart';
import 'package:mobile/features/auth/domain/third_party_requester_session_repository.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';
import 'package:mobile/features/third_party_requester/application/requester_intake_bloc.dart';
import 'package:mobile/features/third_party_requester/application/requester_workspace_bloc.dart';
import 'package:mobile/features/third_party_requester/domain/requester_models.dart';
import 'package:mobile/features/third_party_requester/domain/requester_repository.dart';
import 'package:mobile/features/third_party_requester/presentation/requester_auth_pages.dart';
import 'package:mobile/features/third_party_requester/presentation/requester_home_page.dart';
import 'package:mobile/features/third_party_requester/presentation/requester_intake_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('requester signup shows API-shaped account fields', (
    tester,
  ) async {
    final sessions = _FakeSessionRepository();
    await tester.pumpWidget(
      _app(
        BlocProvider(
          create: (_) => ThirdPartyRequesterSessionBloc(sessions),
          child: const RequesterRegistrationPage(),
        ),
      ),
    );
    expect(find.textContaining('Create requester account'), findsOneWidget);
    expect(find.text('Full name'), findsWidgets);
    expect(find.text('Email address'), findsWidgets);
    expect(find.text('Password'), findsWidgets);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(sessions.registrations, 0);
    expect(find.text('Enter your name'), findsOneWidget);
  });

  testWidgets('requester signup enforces the API password policy', (
    tester,
  ) async {
    final sessions = _FakeSessionRepository();
    await tester.pumpWidget(
      _app(
        BlocProvider(
          create: (_) => ThirdPartyRequesterSessionBloc(sessions),
          child: const RequesterRegistrationPage(),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Fictional Requester');
    await tester.enterText(fields.at(1), 'requester@example.test');
    await tester.enterText(fields.at(2), 'password123');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(sessions.registrations, 0);
    expect(
      find.text(
        'Use 12+ characters with uppercase, lowercase, number and symbol',
      ),
      findsOneWidget,
    );

    await tester.enterText(fields.at(2), 'ValidPass12!');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(sessions.registrations, 1);
    expect(find.text('Account created'), findsWidgets);
  });

  testWidgets('requester sign in is separate and describes the role boundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BlocProvider(
          create: (_) =>
              ThirdPartyRequesterSessionBloc(_FakeSessionRepository()),
          child: const RequesterSignInPage(),
        ),
      ),
    );
    expect(find.text('Already have an account?'), findsNothing);
    expect(find.textContaining('separate requester account'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.textContaining('Create requester account'), findsOneWidget);
  });

  testWidgets('account prompts sit side by side in English and Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final locale in const [Locale('en'), Locale('ar')]) {
      final sessions = _FakeSessionRepository();
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => ThirdPartyRequesterSessionBloc(sessions),
            child: const RequesterRegistrationPage(),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final registerFooter = find.text(
        locale.languageCode == 'ar'
            ? 'لديك حساب بالفعل؟\u00a0تسجيل الدخول'
            : 'Already have an account? Sign in',
      );
      expect(registerFooter, findsOneWidget);
      expect(tester.widget<Text>(registerFooter).textAlign, TextAlign.center);

      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => ThirdPartyRequesterSessionBloc(sessions),
            child: const RequesterSignInPage(),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final signInFooter = find.text(
        locale.languageCode == 'ar'
            ? 'ليس لديك حساب؟\u00a0إنشاء حساب مقدّم طلب'
            : 'New to Helping Hands? Create requester account',
      );
      expect(signInFooter, findsOneWidget);
      expect(tester.widget<Text>(signInFooter).textAlign, TextAlign.center);
    }
  });

  testWidgets(
    'requester home shows only API own-request results and empty state',
    (tester) async {
      final repo = _FakeRequesterRepository()
        ..page = RequesterPage(items: [_summary]);
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) =>
                RequesterWorkspaceBloc(repo)
                  ..add(const RequesterRequestsOpened()),
            child: const RequesterHomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('HH-2030-0042'), findsOneWidget);
      expect(find.text('Submitted'), findsOneWidget);
      final emptyRepo = _FakeRequesterRepository()
        ..page = const RequesterPage(items: []);
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) =>
                RequesterWorkspaceBloc(emptyRepo)
                  ..add(const RequesterRequestsOpened()),
            child: const RequesterHomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No requests yet'), findsOneWidget);
    },
  );

  testWidgets('intake requires both confirmations before sending', (
    tester,
  ) async {
    final repo = _FakeRequesterRepository();
    await tester.pumpWidget(
      _app(
        BlocProvider(
          create: (_) => RequesterIntakeBloc(
            repo,
            idempotencyKeyFactory: () => 'fictional-key',
          ),
          child: const RequesterIntakePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('About the person'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Fictional person',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Fictional household needs',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Needs'), findsWidgets);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food basket · Family package').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Review request'), findsOneWidget);
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();
    expect(repo.submissions, 0);
    expect(
      find.text('Confirm authority and information sharing to continue.'),
      findsOneWidget,
    );
  });

  testWidgets('progress screens clarify reports are not proof of delivery', (
    tester,
  ) async {
    final repo = _FakeRequesterRepository()..progress = _progress;
    await tester.pumpWidget(
      _app(
        BlocProvider(
          create: (_) =>
              RequesterWorkspaceBloc(repo)
                ..add(const RequesterProgressOpened('fictional-id')),
          child: const RequesterProgressPage(requestId: 'fictional-id'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Progress and updates'), findsOneWidget);
    expect(find.textContaining('not independent proof'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('No updates have been recorded yet.'), findsOneWidget);
  });
}

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  key: UniqueKey(),
  theme: AppTheme.light,
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: child,
);

final _summary = RequesterRequestSummary(
  id: 'fictional-id',
  reference: 'HH-2030-0042',
  status: 'Submitted',
  version: 'v1',
);
final _progress = RequesterProgress(
  request: const RequesterProgressRecord(
    id: 'fictional-id',
    reference: 'HH-2030-0042',
    status: 'Submitted',
    description: 'Fictional need',
    version: 'v1',
  ),
  needs: const [
    RequesterNeedRecord(
      id: 'need-1',
      serviceName: 'Food basket',
      standardName: 'Family package',
      quantity: 1,
      status: 'Submitted',
    ),
  ],
  priorHelp: const {},
  priorHelpFiles: const [],
  reports: const [
    RequesterReport(
      id: 'outcome-1',
      reference: 'OUT-001',
      description: 'Participant report for sample data',
      reportedQuantity: 1,
      status: 'Accepted',
      organization: 'Sample charity',
      hasOpenDispute: false,
    ),
  ],
  clearedFiles: const [],
  feedback: const [],
  history: const [],
);

class _FakeSessionRepository implements ThirdPartyRequesterSessionRepository {
  int registrations = 0;
  @override
  Future<ThirdPartyRequesterAccount> register(
    ThirdPartyRequesterRegistration request,
  ) async {
    registrations++;
    return const ThirdPartyRequesterAccount(
      accountId: 'fictional-account',
      displayName: 'Fictional',
      email: 'fictional@example.test',
    );
  }

  @override
  Future<SessionUser> signIn({
    required String email,
    required String password,
  }) async => const SessionUser(
    id: 'fictional-account',
    displayName: 'Fictional',
    email: 'fictional@example.test',
    roles: ['ThirdPartyRequester'],
  );
  @override
  Future<SessionUser> currentUser() async => signIn(email: '', password: '');
  @override
  Future<void> signOut() async {}
}

class _FakeRequesterRepository implements ThirdPartyRequesterRepository {
  int submissions = 0;
  RequesterPage page = const RequesterPage(items: []);
  RequesterProgress progress = _progress;
  @override
  Future<List<CatalogChoice>> loadCatalog() async => const [
    CatalogChoice(
      categoryCode: 'food',
      serviceName: 'Food basket',
      standardName: 'Family package',
      standardVersionId: 'standard-v1',
      components: [],
    ),
  ];
  @override
  Future<RequesterReceipt> submit(
    RequesterIntakeSubmission submission, {
    required String idempotencyKey,
  }) async {
    submissions++;
    return const RequesterReceipt(
      id: 'fictional-id',
      reference: 'HH-2030-0042',
    );
  }

  @override
  Future<RequesterPage> loadOwnRequests({
    String? cursor,
    int limit = 25,
  }) async => page;
  @override
  Future<RequesterProgress> loadProgress(String requestId) async => progress;
  @override
  Future<RequesterAttachment> uploadPriorHelpEvidence({
    required String requestId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
  }) async => const RequesterAttachment(
    id: 'file-1',
    originalName: 'sample.pdf',
    mediaType: 'application/pdf',
    sizeBytes: 10,
  );
  @override
  Future<RequesterAttachmentDownload> downloadPriorHelpEvidence(
    String requestId,
    String attachmentId,
  ) async => const RequesterAttachmentDownload(
    bytes: [],
    mediaType: 'application/pdf',
    fileName: 'sample.pdf',
  );
  @override
  Future<RequesterAttachmentDownload> downloadClearedOutcomeEvidence(
    String requestId,
    String attachmentId,
  ) async => const RequesterAttachmentDownload(
    bytes: [],
    mediaType: 'application/pdf',
    fileName: 'sample.pdf',
  );
  @override
  Future<void> submitFeedback({
    required String requestId,
    required String outcomeId,
    required String choice,
    required String? reason,
    required String version,
  }) async {}
}
