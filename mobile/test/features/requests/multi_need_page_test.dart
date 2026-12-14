import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/requests/application/multi_need_bloc.dart';
import 'package:mobile/features/requests/domain/beneficiary_request.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';
import 'package:mobile/features/requests/presentation/multi_need_request_page.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    'selects, edits quantity, reviews, confirms, and displays server receipt',
    (tester) async {
      final repo = DemoRepository();
      await pumpMultiNeed(tester, repo);
      await tester.tap(find.text('Fictional food box'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fictional health pack'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '2.5');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).last,
        'Fictional household request',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'I confirm I am authorized to submit this request for myself or my family.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byType(Checkbox).first);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      await tester.ensureVisible(find.byType(Checkbox).last);
      await tester.tap(find.byType(Checkbox).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Submit request now'));
      await tester.tap(find.text('Submit request now'));
      await tester.pumpAndSettle();

      expect(repo.submissions.single.needs, hasLength(2));
      expect(repo.submissions.single.needs.first.quantity, '2.5');
      expect(repo.submissions.single.authorityConfirmed, isTrue);
      expect(repo.submissions.single.sharingAgreed, isTrue);
      expect(find.text('Your request was submitted'), findsOneWidget);
      expect(find.text('REQ-FICTIONAL-42'), findsOneWidget);
    },
  );

  testWidgets('blocks empty selection and supports removing an added line', (
    tester,
  ) async {
    await pumpMultiNeed(tester, DemoRepository());
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Select at least one catalog standard.'), findsOneWidget);
    await tester.tap(find.text('Fictional food box'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Select at least one catalog standard.'), findsOneWidget);
  });

  testWidgets('requires a request description before review can advance', (
    tester,
  ) async {
    await pumpMultiNeed(tester, DemoRepository());
    await tester.tap(find.text('Fictional food box'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Add a short description before continuing.'),
      findsOneWidget,
    );
  });

  testWidgets('uncertain write is not presented as success', (tester) async {
    final repo = DemoRepository()
      ..failure = const MultiNeedFailure(
        MultiNeedFailureType.outcomeUnconfirmed,
      );
    await pumpMultiNeed(tester, repo);
    await completeFormUntilConfirm(tester);
    await tester.ensureVisible(find.text('Submit request now'));
    await tester.tap(find.text('Submit request now'));
    await tester.pumpAndSettle();
    expect(find.textContaining("couldn't confirm the result"), findsOneWidget);
    expect(find.text('Your request was submitted'), findsNothing);
    expect(repo.submissions, hasLength(1));
  });

  testWidgets('renders the wizard in Arabic right-to-left layout', (
    tester,
  ) async {
    await pumpMultiNeed(tester, DemoRepository(), locale: const Locale('ar'));
    final title = find.text('اختر الاحتياجات من الدليل الحالي');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}

Future<void> completeFormUntilConfirm(WidgetTester tester) async {
  await tester.tap(find.text('Fictional food box'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.drag(find.byType(ListView), const Offset(0, -400));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, 'Fictional request');
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.drag(find.byType(ListView), const Offset(0, -400));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(Checkbox).first);
  await tester.tap(find.byType(Checkbox).first);
  await tester.pump();
  await tester.ensureVisible(find.byType(Checkbox).last);
  await tester.tap(find.byType(Checkbox).last);
  await tester.pumpAndSettle();
}

Future<void> pumpMultiNeed(
  WidgetTester tester,
  DemoRepository repository, {
  Locale? locale,
}) async {
  await tester.pumpWidget(
    RepositoryProvider<MultiNeedRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => MultiNeedBloc(repository),
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MultiNeedRequestPage(
            user: SessionUser(
              id: 'fictional-user',
              displayName: 'Demo',
              email: 'demo@example.test',
              roles: ['Beneficiary'],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const food = CatalogChoice(
  categoryCode: 'FOOD',
  serviceName: 'Food support',
  standardName: 'Fictional food box',
  standardVersionId: 'v-food',
  components: [CatalogComponent(name: 'Rice', quantity: 2, unit: 'kg')],
);
const health = CatalogChoice(
  categoryCode: 'HEALTH',
  serviceName: 'Health support',
  standardName: 'Fictional health pack',
  standardVersionId: 'v-health',
  components: [CatalogComponent(name: 'Soap', quantity: 1, unit: 'bar')],
);

class DemoRepository implements MultiNeedRepository {
  MultiNeedFailure? failure;
  final submissions = <MultiNeedSubmission>[];
  @override
  Future<List<CatalogChoice>> loadCatalog() async => [food, health];
  @override
  Future<BeneficiaryRequest> submit(
    MultiNeedSubmission submission, {
    profileHint,
  }) async {
    submissions.add(submission);
    if (failure case final value?) throw value;
    return const BeneficiaryRequest(
      id: 'request-id',
      reference: 'REQ-FICTIONAL-42',
      isMultiNeed: true,
      description: 'Fictional request',
      status: 'Submitted',
      createdAt: null,
    );
  }
}
