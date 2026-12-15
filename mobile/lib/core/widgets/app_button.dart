import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final primary = variant == AppButtonVariant.primary;
    final foreground = primary ? AppColors.white : AppColors.action;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isEnabled && !isLoading ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: primary ? AppColors.action : AppColors.white,
          foregroundColor: foreground,
          disabledBackgroundColor: primary
              ? AppColors.action.withValues(alpha: 0.55)
              : AppColors.white,
          disabledForegroundColor: foreground.withValues(alpha: 0.65),
          side: BorderSide(color: AppColors.action, width: primary ? 0 : 1),
          minimumSize: const Size(0, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'DMSans',
            fontFamilyFallback: ['NotoSansArabic'],
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: isLoading
            ? Semantics(
                label: label,
                liveRegion: true,
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
