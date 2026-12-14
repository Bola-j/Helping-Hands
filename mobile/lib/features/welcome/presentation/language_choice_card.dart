import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/locale_cubit.dart';

class LanguageChoiceCard extends StatelessWidget {
  const LanguageChoiceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final selectedLanguage = Localizations.localeOf(context).languageCode;
    final stackedOptions = MediaQuery.textScalerOf(context).scale(15) > 24;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              strings.chooseLanguage,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: AppColors.ink,
                fontFamily: 'DMSans',
                fontFamilyFallback: ['NotoSansArabic'],
                fontSize: 16,
                height: 24 / 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (stackedOptions) ...[
            _LanguageOption(
              languageCode: 'en',
              label: strings.english,
              selected: selectedLanguage == 'en',
            ),
            const SizedBox(height: 8),
            _LanguageOption(
              languageCode: 'ar',
              label: strings.arabic,
              selected: selectedLanguage == 'ar',
            ),
          ] else
            Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(
                  child: _LanguageOption(
                    languageCode: 'en',
                    label: strings.english,
                    selected: selectedLanguage == 'en',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LanguageOption(
                    languageCode: 'ar',
                    label: strings.arabic,
                    selected: selectedLanguage == 'ar',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.languageCode,
    required this.label,
    required this.selected,
  });

  final String languageCode;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final borderWidth = selected ? 2.0 : 1.0;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          borderRadius: 12,
          borderWidth: borderWidth,
          selected: selected,
          onTap: () => context.read<LocaleCubit>().select(Locale(languageCode)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Row(
                textDirection: TextDirection.ltr,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontFamily: languageCode == 'ar'
                            ? 'NotoSansArabic'
                            : 'DMSans',
                        fontFamilyFallback: languageCode == 'ar'
                            ? const ['DMSans']
                            : null,
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      'assets/icons/selected-check.svg',
                      width: 16,
                      height: 16,
                      excludeFromSemantics: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
