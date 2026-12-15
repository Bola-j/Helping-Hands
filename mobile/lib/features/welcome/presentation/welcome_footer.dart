import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../third_party_requester/presentation/requester_copy.dart';

class WelcomeFooter extends StatelessWidget {
  const WelcomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final requesterCopy = RequesterCopy.of(context);
    return AppCard(
      padding: const EdgeInsets.all(12),
      backgroundColor: AppColors.white,
      borderRadius: 28,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 180),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            AppButton(
              label: strings.createBeneficiaryAccount,
              variant: AppButtonVariant.primary,
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.createAccount),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.requesterSignIn),
              icon: const Icon(Icons.group_add_outlined, size: 19),
              label: Text(requesterCopy.welcome),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: strings.signInExistingAccount,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.signIn),
            ),
            const SizedBox(height: 12),
            Container(
              width: 128,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.all(Radius.circular(999)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
