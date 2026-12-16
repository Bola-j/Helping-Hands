import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/welcome/application/locale_cubit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

/// A consistently labelled, touch-sized control for switching app language.
class AppLanguageToggle extends StatelessWidget {
  const AppLanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context);
    final switchingToArabic = current.languageCode != 'ar';
    final next = switchingToArabic ? const Locale('ar') : const Locale('en');
    final strings = AppLocalizations.of(context);
    final label = switchingToArabic
        ? strings.switchToArabic
        : strings.switchToEnglish;

    return OutlinedButton(
      onPressed: () => context.read<LocaleCubit>().select(next),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.line),
        shape: const StadiumBorder(),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Semantics(
        excludeSemantics: true,
        label: label,
        child: Text(current.languageCode.toUpperCase()),
      ),
    );
  }
}
