import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import 'requester_copy.dart';

class RequesterHeader extends StatelessWidget {
  const RequesterHeader({required this.title, this.action, super.key});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
    child: Row(
      children: [
        IconButton(
          tooltip: RequesterCopy.of(context).back,
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back,
            textDirection: Directionality.of(context),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?action,
      ],
    ),
  );
}

class RequesterHeroIcon extends StatelessWidget {
  const RequesterHeroIcon({required this.icon, super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 76,
      height: 76,
      decoration: const BoxDecoration(
        color: AppColors.peach,
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(17),
      child: Icon(icon, color: AppColors.action, size: 42),
    ),
  );
}

class RequesterInlineMessage extends StatelessWidget {
  const RequesterInlineMessage({
    required this.text,
    this.warning = false,
    super.key,
  });
  final String text;
  final bool warning;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: warning ? AppColors.peach : AppColors.error.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: warning
            ? AppColors.ochre
            : AppColors.error.withValues(alpha: .35),
      ),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: warning ? AppColors.warning : AppColors.error,
        height: 1.4,
      ),
    ),
  );
}

class RequesterStatePanel extends StatelessWidget {
  const RequesterStatePanel({
    required this.title,
    required this.message,
    required this.onRetry,
    this.actionLabel,
    super.key,
  });
  final String title, message;
  final VoidCallback onRetry;
  final String? actionLabel;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 42,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          AppButton(
            label: actionLabel ?? RequesterCopy.of(context).reload,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}

class RequesterSectionTitle extends StatelessWidget {
  const RequesterSectionTitle(this.title, {this.trailing, super.key});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class RequesterFieldLabel extends StatelessWidget {
  const RequesterFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
    ),
  );
}

String requesterStatusLabel(RequesterCopy copy, String status) =>
    switch (status.toLowerCase()) {
      'submitted' => copy.arabic ? 'تم الإرسال' : 'Submitted',
      'underreview' ||
      'under review' ||
      'inreview' => copy.arabic ? 'قيد المراجعة' : 'Under review',
      'referred' => copy.arabic ? 'تمت الإحالة' : 'Referred',
      'inprogress' ||
      'in progress' => copy.arabic ? 'جارٍ المتابعة' : 'In progress',
      'completed' || 'closed' => copy.arabic ? 'مكتمل' : 'Completed',
      'accepted' => copy.arabic ? 'تمت مراجعة التقرير' : 'Report reviewed',
      'declined' => copy.arabic ? 'لم يُقبل التقرير' : 'Report not accepted',
      'unresolved' => copy.arabic ? 'يحتاج إلى متابعة' : 'Follow-up needed',
      'returnedforclarification' || 'clarificationrequested' =>
        copy.arabic ? 'مطلوب توضيح' : 'Clarification requested',
      _ => status,
    };
