import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/locale_cubit.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [const _LanguageSwitch(), const Spacer()],
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final nextLocale = locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    final strings = AppLocalizations.of(context);
    final label = nextLocale.languageCode == 'ar'
        ? strings.switchToArabic
        : strings.switchToEnglish;
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: AppColors.white,
          shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => context.read<LocaleCubit>().select(nextLocale),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  textDirection: TextDirection.ltr,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.switchLanguage,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontFamily: 'DMSans',
                        fontSize: 13,
                        height: 18 / 13,
                        letterSpacing: 0.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    SvgPicture.asset(
                      'assets/icons/language-globe.svg',
                      width: 16,
                      height: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
