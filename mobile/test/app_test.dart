import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/welcome/presentation/welcome_footer.dart';

Future<void> _loadAppFonts() async {
  for (final entry in <(String, String)>[
    ('Manrope', 'Manrope[wght].ttf'),
    ('DMSans', 'DMSans[opsz,wght].ttf'),
    ('NotoSansArabic', 'NotoSansArabic[wdth,wght].ttf'),
  ]) {
    final loader = FontLoader(entry.$1)
      ..addFont(rootBundle.load('assets/fonts/${entry.$2}'));
    await loader.load();
  }
}

void main() {
  setUpAll(_loadAppFonts);

  testWidgets('starts on the Arabic welcome screen at the Figma viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 884);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.pumpAndSettle();
    expect(find.text('أهلاً بك في أيادي الخير'), findsOneWidget);
    expect(find.text('اختر لغة التطبيق'), findsOneWidget);
    expect(find.text('Helping Hands'), findsOneWidget);
    expect(find.text('إنشاء حساب مستفيد'), findsOneWidget);
    final footerCard = find.ancestor(
      of: find.text('إنشاء حساب مستفيد'),
      matching: find.byType(AppCard),
    );
    expect(tester.widget<AppCard>(footerCard).borderRadius, 28);
    expect(
      tester.getRect(find.byType(AppButton).first).top -
          tester.getRect(find.byType(WelcomeFooter)).top,
      32,
    );
    expect(find.textContaining('المرحلة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('language controls switch all welcome copy to English', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 884);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.tap(find.text('English').first);
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Helping Hands'), findsOneWidget);
    expect(find.text('Choose app language'), findsOneWidget);
    expect(find.textContaining('Phase'), findsNothing);
    expect(find.text('العربية'), findsNWidgets(2));
    final footerCard = find.ancestor(
      of: find.text('Create beneficiary account'),
      matching: find.byType(AppCard),
    );
    expect(tester.widget<AppCard>(footerCard).borderRadius, 28);
    expect(
      tester.getRect(find.byType(AppButton).first).top -
          tester.getRect(find.byType(WelcomeFooter)).top,
      32,
    );
    final welcomeTitle = tester.widget<Text>(
      find.text('Welcome to Helping Hands'),
    );
    expect(welcomeTitle.textAlign, TextAlign.start);
    expect(welcomeTitle.maxLines, isNull);
    expect(
      tester.getSize(find.text('Welcome to Helping Hands')).height,
      greaterThan(36),
    );
    expect(
      Directionality.of(tester.element(find.text('Welcome to Helping Hands'))),
      TextDirection.ltr,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome actions navigate to account creation and sign-in', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 884);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.tap(find.text('إنشاء حساب مستفيد'));
    await tester.pumpAndSettle();
    expect(find.text('الاسم الكامل'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الدخول إلى حساب حالي'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-in-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('sign-in-password')), findsOneWidget);
  });

  testWidgets(
    'requester action is vertically centered between welcome buttons',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 884);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const HelpingHandsApp());

      for (final locale in const [Locale('ar'), Locale('en')]) {
        if (locale.languageCode == 'en') {
          await tester.tap(find.text('English').first);
          await tester.pumpAndSettle();
        }
        final requesterLabel = locale.languageCode == 'ar'
            ? 'طلب لشخص آخر'
            : 'Requesting for someone else';
        final requesterButton = find.ancestor(
          of: find.text(requesterLabel),
          matching: find.byType(TextButton),
        );
        final actions = find.byType(AppButton);
        final topCenter = tester.getRect(actions.first).center.dy;
        final middleCenter = tester.getRect(requesterButton).center.dy;
        final bottomCenter = tester.getRect(actions.last).center.dy;

        expect(middleCenter, closeTo((topCenter + bottomCenter) / 2, 0.5));
      }
    },
  );

  testWidgets('welcome layout remains usable at a narrow viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بك في أيادي الخير'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English welcome adapts to larger text scaling', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.tap(find.text('English').first);
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Helping Hands'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared button exposes disabled and loading states', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Column(
            children: [
              AppButton(label: 'Disabled', onPressed: null, isEnabled: false),
              AppButton(label: 'Loading', onPressed: _noop, isLoading: true),
            ],
          ),
        ),
      ),
    );

    final buttons = tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    );
    expect(buttons.every((button) => button.onPressed == null), isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  test('shared theme uses approved brand tokens and font roles', () {
    final theme = AppTheme.light;
    expect(theme.scaffoldBackgroundColor, AppColors.cream);
    expect(theme.colorScheme.primary, AppColors.action);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'DMSans');
    expect(theme.textTheme.displayMedium?.fontFamily, 'Manrope');
    expect(
      theme.textTheme.bodyMedium?.fontFamilyFallback,
      contains('NotoSansArabic'),
    );
  });

  test('key text and status colors meet WCAG AA contrast', () {
    expect(
      _contrast(AppColors.ink, AppColors.cream),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.muted, AppColors.cream),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.action, AppColors.white),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.warningText, AppColors.warningBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.error, AppColors.peach),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('Arabic welcome keeps RTL alignment at large text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 884);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const HelpingHandsApp());
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text('أهلاً بك في أيادي الخير'));
    expect(title.textAlign, TextAlign.start);
    expect(
      Directionality.of(tester.element(find.text('أهلاً بك في أيادي الخير'))),
      TextDirection.rtl,
    );
    expect(find.text('Helping Hands'), findsOneWidget);
    await tester.ensureVisible(find.text('تسجيل الدخول إلى حساب حالي'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('تسجيل الدخول إلى حساب حالي')).bottom,
      lessThanOrEqualTo(tester.view.physicalSize.height),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'English language option stays intact at accessibility text size',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 884);
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2.2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );

      await tester.pumpWidget(const HelpingHandsApp());
      await tester.tap(find.text('English').first);
      await tester.pumpAndSettle();

      final options = find.text('English');
      expect(options, findsWidgets);
      expect(tester.getSize(options.last).height, lessThan(55));
      await tester.ensureVisible(find.text('Sign in to an existing account'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shared form field exposes error and disabled states', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: AppTextField(
            label: 'Email',
            enabled: false,
            errorText: 'Enter a valid email',
          ),
        ),
      ),
    );

    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.enabled, isFalse);
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('shared card exposes selection and tap behavior', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppCard(
            selected: true,
            onTap: () => tapped = true,
            child: const Text('Selected card'),
          ),
        ),
      ),
    );

    expect(tester.widget<AppCard>(find.byType(AppCard)).selected, isTrue);
    await tester.tap(find.text('Selected card'));
    expect(tapped, isTrue);
  });
}

void _noop() {}

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}
