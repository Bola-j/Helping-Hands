import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'language_choice_card.dart';
import 'scope_notice.dart';

class WelcomeContent extends StatelessWidget {
  const WelcomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WelcomeHero(
            title: strings.welcomeTitle,
            description: strings.welcomeSubtitle,
          ),
          const SizedBox(height: 28),
          const LanguageChoiceCard(),
          const SizedBox(height: 28),
          ScopeNotice(text: strings.scopeNotice),
        ],
      ),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/brand/helping-hands-mark.png',
                  width: 48,
                  height: 52,
                  fit: BoxFit.contain,
                  semanticLabel: 'Helping Hands',
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Helping Hands',
                    textDirection: TextDirection.ltr,
                    softWrap: true,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textDirection: textDirection,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontFamily: textDirection == TextDirection.rtl
                        ? 'NotoSansArabic'
                        : 'Manrope',
                    fontFamilyFallback: const ['DMSans', 'NotoSansArabic'],
                    fontSize: 28,
                    height: 36 / 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 324),
                  child: Text(
                    description,
                    textDirection: textDirection,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontFamily: 'DMSans',
                      fontFamilyFallback: ['NotoSansArabic'],
                      fontSize: 14,
                      height: 21 / 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
