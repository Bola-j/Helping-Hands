import 'package:flutter/material.dart';
import 'app_language_toggle.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

class FlowScreenHeader extends StatelessWidget {
  const FlowScreenHeader({this.showBack = true, super.key});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      height: 72,
      padding: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            const AppLanguageToggle(),
            const Spacer(),
            if (showBack)
              SizedBox.square(
                dimension: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.maybePop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.border),
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    semanticLabel: strings.back,
                    textDirection: Directionality.of(context),
                  ),
                ),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }
}
