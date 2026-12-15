import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../app/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/localized_values.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_language_toggle.dart';
import '../../../core/widgets/beneficiary_bottom_navigation.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/domain/session_user.dart';
import '../application/request_progress_bloc.dart';
import '../domain/request_progress.dart';
import '../domain/request_progress_failure.dart';
import 'request_widgets.dart';

class RequestDetailsPage extends StatelessWidget {
  const RequestDetailsPage({
    required this.user,
    required this.requestId,
    super.key,
  });

  final SessionUser user;
  final String requestId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.canvas,
    appBar: const _RequestProgressHeader(),
    bottomNavigationBar: BeneficiaryBottomNavigation(
      selected: BeneficiaryNavigationItem.requests,
      onSelected: (item) => _navigate(context, item, user),
    ),
    body: SafeArea(
      top: false,
      child: BlocListener<RequestProgressBloc, RequestProgressState>(
        listenWhen: (_, state) =>
            state is RequestProgressFailed &&
                state.failure == RequestProgressFailureType.sessionExpired ||
            state is RequestProgressLoaded && state.responseSubmitted,
        listener: (context, state) {
          if (state is RequestProgressFailed) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.sessionExpired,
              (route) => route.isFirst,
            );
          } else if (state is RequestProgressLoaded &&
              state.responseSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context).requestClarificationSubmitted,
                ),
              ),
            );
            context.read<RequestProgressBloc>().add(
              const RequestProgressRefreshed(),
            );
          }
        },
        child: BlocBuilder<RequestProgressBloc, RequestProgressState>(
          builder: (context, state) => _body(context, state),
        ),
      ),
    ),
  );

  Widget _body(BuildContext context, RequestProgressState state) =>
      switch (state) {
        RequestProgressLoading() => _centerMessage(
          AppLocalizations.of(context).requestLoading,
          loading: true,
        ),
        RequestProgressFailed(:final failure) => _failure(context, failure),
        RequestProgressSubmitting(:final progress) => _loaded(
          context,
          progress,
          submitting: true,
        ),
        RequestProgressLoaded(:final progress, :final refreshing) => _loaded(
          context,
          progress,
          refreshing: refreshing,
          state: state,
        ),
      };

  Widget _loaded(
    BuildContext context,
    RequestProgress progress, {
    bool refreshing = false,
    bool submitting = false,
    RequestProgressState? state,
  }) {
    final strings = AppLocalizations.of(context);
    return RefreshIndicator(
      color: AppColors.action,
      onRefresh: () async {
        final bloc = context.read<RequestProgressBloc>();
        final refreshed = bloc.stream.firstWhere(
          (state) =>
              state is RequestProgressFailed ||
              state is RequestProgressLoaded && !state.refreshing,
        );
        bloc.add(const RequestProgressRefreshed());
        await refreshed;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          _StatusOverview(progress: progress),
          if (progress.description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 12),
            _DescriptionCard(description: progress.description!),
          ],
          if (state is RequestProgressLoaded &&
              state.refreshFailure != null) ...[
            const SizedBox(height: 12),
            _MessageCard(
              icon: Icons.sync_problem_outlined,
              title: strings.requestProgressStale,
              message: strings.requestProgressStaleBody,
              actionLabel: strings.requestProgressRefresh,
              onPressed: () => context.read<RequestProgressBloc>().add(
                const RequestProgressRefreshed(),
              ),
            ),
          ],
          if (state is RequestProgressLoaded &&
              state.actionFailure != null) ...[
            const SizedBox(height: 12),
            _MessageCard(
              icon: Icons.info_outline,
              title: _actionFailureTitle(strings),
              message: _actionFailureBody(strings, state.actionFailure!),
              actionLabel: strings.requestProgressRefresh,
              onPressed: () => context.read<RequestProgressBloc>().add(
                const RequestProgressRefreshed(),
              ),
            ),
          ],
          if (progress.status == 'Clarification' && !progress.isMultiNeed) ...[
            const SizedBox(height: 12),
            _ClarificationNotice(
              title: strings.requestClarificationTitle,
              message: strings.requestClarificationBody,
              reason: null,
              actionLabel: strings.requestClarificationUpdateRequest,
              isLoading: submitting,
              onRespond: () =>
                  _showClarificationDialog(context, progress, needId: null),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            strings.requestProgressNeedsTitle,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...progress.needs.map(
            (need) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NeedProgressCard(
                need: need,
                clarificationReason: need.id == null
                    ? null
                    : progress.clarificationNotes[need.id],
                isLoading: submitting,
                onRespond: need.status == 'Clarification' && need.id != null
                    ? () => _showClarificationDialog(
                        context,
                        progress,
                        needId: need.id,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const _ReportDisclaimer(),
          const SizedBox(height: 14),
          AppButton(
            label: strings.requestProgressHistoryButton,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    RequestHistoryPage(user: user, progress: progress),
              ),
            ),
          ),
          if (refreshing) ...[
            const SizedBox(height: 8),
            const Center(
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showClarificationDialog(
    BuildContext context,
    RequestProgress progress, {
    required String? needId,
  }) async {
    final strings = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: needId == null ? progress.description ?? '' : '',
    );
    final formKey = GlobalKey<FormState>();
    final isRequestDescription = needId == null;
    final response = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isRequestDescription
              ? strings.requestClarificationUpdateRequest
              : strings.requestClarificationRespond,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            maxLength: isRequestDescription ? 4000 : 2000,
            decoration: InputDecoration(
              labelText: isRequestDescription
                  ? strings.multiNeedDescription
                  : strings.requestClarificationExplain,
              hintText: isRequestDescription
                  ? strings.requestClarificationDescriptionHint
                  : strings.requestClarificationBody,
              border: const OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? strings.requestClarificationInvalid
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.requestClarificationCancel),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: Text(strings.requestClarificationSubmit),
          ),
        ],
      ),
    );
    controller.dispose();
    if (response == null || !context.mounted) return;
    context.read<RequestProgressBloc>().add(
      ClarificationResponseRequested(needId: needId, response: response),
    );
  }

  Widget _failure(BuildContext context, RequestProgressFailureType failure) {
    final strings = AppLocalizations.of(context);
    final message = switch (failure) {
      RequestProgressFailureType.sessionExpired =>
        strings.requestProgressExpired,
      RequestProgressFailureType.denied => strings.requestProgressDenied,
      RequestProgressFailureType.notAvailable =>
        strings.requestProgressNotAvailable,
      RequestProgressFailureType.unavailable =>
        strings.requestProgressUnavailable,
      RequestProgressFailureType.stale => strings.requestClarificationStale,
      RequestProgressFailureType.invalid => strings.requestClarificationInvalid,
      RequestProgressFailureType.outcomeUnconfirmed =>
        strings.requestClarificationOutcomeUnknown,
      RequestProgressFailureType.unexpected =>
        strings.requestProgressUnexpected,
    };
    return _centerMessage(
      message,
      action:
          failure == RequestProgressFailureType.unavailable ||
              failure == RequestProgressFailureType.unexpected
          ? strings.requestProgressRefresh
          : null,
      onPressed: () => context.read<RequestProgressBloc>().add(
        RequestProgressRequested(requestId),
      ),
    );
  }

  Widget _centerMessage(
    String message, {
    bool loading = false,
    String? action,
    VoidCallback? onPressed,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const CircularProgressIndicator(color: AppColors.action)
          else
            const Icon(
              Icons.cloud_off_outlined,
              color: AppColors.supportingText,
              size: 32,
            ),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: action,
              variant: AppButtonVariant.secondary,
              onPressed: onPressed,
            ),
          ],
        ],
      ),
    ),
  );
}

class RequestHistoryPage extends StatelessWidget {
  const RequestHistoryPage({
    required this.user,
    required this.progress,
    super.key,
  });

  final SessionUser user;
  final RequestProgress progress;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final events = progress.newestFirst;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(strings.requestHistoryTitle),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy,
      ),
      bottomNavigationBar: BeneficiaryBottomNavigation(
        selected: BeneficiaryNavigationItem.requests,
        onSelected: (item) => _navigate(context, item, user),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(
            strings.requestHistorySubtitle(isolateLtr(progress.reference)),
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.supportingText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            AppCard(
              child: Text(
                strings.requestHistoryEmpty,
                textAlign: TextAlign.center,
              ),
            )
          else
            ...events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HistoryEntry(
                  event: event,
                  needName: _needNameFor(progress, event.entityId),
                  dateLabel:
                      event.occurredAt == DateTime.fromMillisecondsSinceEpoch(0)
                      ? strings.requestHistoryTimeUnknown
                      : DateFormat.yMMMMd(
                          locale,
                        ).add_jm().format(event.occurredAt.toLocal()),
                ),
              ),
            ),
          const SizedBox(height: 4),
          const _ReportDisclaimer(),
        ],
      ),
    );
  }
}

class _RequestProgressHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const _RequestProgressHeader();

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AppBar(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.navy,
      title: Text(strings.requestDetailsTitle),
      actions: const [AppLanguageToggle()],
    );
  }
}

class _StatusOverview extends StatelessWidget {
  const _StatusOverview({required this.progress});
  final RequestProgress progress;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  progress.reference,
                  textDirection: TextDirection.ltr,
                  textAlign: ltrTextAlignForLocale(context),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RequestStatusBadge(status: progress.status ?? ''),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            strings.requestProgressOverview,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.supportingText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.description});
  final String description;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Text(
      description,
      textAlign: TextAlign.start,
      style: const TextStyle(color: AppColors.inkSoft, height: 1.5),
    ),
  );
}

class _NeedProgressCard extends StatelessWidget {
  const _NeedProgressCard({
    required this.need,
    required this.clarificationReason,
    required this.isLoading,
    required this.onRespond,
  });

  final NeedProgress need;
  final String? clarificationReason;
  final bool isLoading;
  final VoidCallback? onRespond;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final amount = need.requiredQuantity;
    final progress = amount == null || amount <= 0
        ? 0.0
        : (need.acceptedQuantity / amount).toDouble().clamp(0.0, 1.0);
    final name = [
      need.service,
      need.standard,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name.isEmpty ? strings.requestProgressNeedsTitle : name,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (need.status?.isNotEmpty == true) ...[
                const SizedBox(width: 8),
                RequestStatusBadge(status: need.status!),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _QuantityRow(
            label: strings.requestProgressRequired,
            value: _quantity(need.requiredQuantity, locale),
          ),
          _QuantityRow(
            label: strings.requestProgressAssigned,
            value: _quantity(need.assignedQuantity, locale),
          ),
          _QuantityRow(
            label: strings.requestProgressAccepted,
            value: _quantity(need.acceptedQuantity, locale),
          ),
          if (need.remainingQuantity != null)
            _QuantityRow(
              label: strings.requestProgressRemaining,
              value: _quantity(need.remainingQuantity, locale),
            ),
          if (need.requiredQuantity != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              semanticsLabel: strings.requestProgressAcceptedPercent(
                (progress * 100).round(),
              ),
              semanticsValue: ((progress * 100).round()).toString(),
              color: AppColors.action,
              backgroundColor: AppColors.line,
              minHeight: 6,
              borderRadius: BorderRadius.circular(20),
            ),
          ],
          if (need.assignments.isEmpty) ...[
            const SizedBox(height: 10),
            Text(
              strings.requestProgressNoAssignments,
              textAlign: TextAlign.start,
              style: const TextStyle(color: AppColors.supportingText),
            ),
          ],
          ...need.assignments.map(
            (assignment) => _AssignmentDetails(assignment: assignment),
          ),
          if (need.status == 'Clarification') ...[
            const SizedBox(height: 12),
            _ClarificationNotice(
              title: strings.requestClarificationTitle,
              message: strings.requestClarificationBody,
              reason: clarificationReason,
              actionLabel: strings.requestClarificationRespond,
              isLoading: isLoading,
              onRespond: onRespond,
            ),
          ],
          if ((need.remainingQuantity ?? 0) > 0 &&
              need.status != 'Clarification') ...[
            const SizedBox(height: 12),
            _InfoBanner(
              icon: Icons.info_outline,
              message: strings.requestProgressUnresolved,
              color: AppColors.info,
            ),
          ],
        ],
      ),
    );
  }

  String _quantity(num? value, Locale locale) =>
      value == null ? '—' : localizedNumber(value, locale);
}

class _AssignmentDetails extends StatelessWidget {
  const _AssignmentDetails({required this.assignment});
  final RequestAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  assignment.reference,
                  textDirection: TextDirection.ltr,
                  textAlign: ltrTextAlignForLocale(context),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              RequestStatusBadge(status: assignment.status),
            ],
          ),
          if (assignment.scopeDescription.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(assignment.scopeDescription, textAlign: TextAlign.start),
          ],
          const SizedBox(height: 6),
          _QuantityRow(
            label: strings.requestProgressAssigned,
            value: localizedNumber(
              assignment.assignedQuantity,
              Localizations.localeOf(context),
            ),
          ),
          _QuantityRow(
            label: strings.requestProgressAccepted,
            value: localizedNumber(
              assignment.acceptedQuantity,
              Localizations.localeOf(context),
            ),
          ),
          ...assignment.reports.map(
            (report) => _ParticipantReportCard(report: report),
          ),
        ],
      ),
    );
  }
}

class _ParticipantReportCard extends StatelessWidget {
  const _ParticipantReportCard({required this.report});
  final ParticipantReport report;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final submittedAt = report.submittedAt;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.requestProgressParticipantReport,
                  textAlign: TextAlign.start,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              RequestStatusBadge(status: report.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            report.reference,
            textDirection: TextDirection.ltr,
            textAlign: ltrTextAlignForLocale(context),
          ),
          if (report.description.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(report.description, textAlign: TextAlign.start),
          ],
          _QuantityRow(
            label: strings.requestProgressReported,
            value: localizedNumber(
              report.reportedQuantity,
              Localizations.localeOf(context),
            ),
          ),
          if (submittedAt != null)
            Text(
              DateFormat.yMMMMd(locale).add_jm().format(submittedAt.toLocal()),
              textAlign: TextAlign.start,
              style: const TextStyle(color: AppColors.supportingText),
            ),
        ],
      ),
    );
  }
}

class _QuantityRow extends StatelessWidget {
  const _QuantityRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.start,
            style: const TextStyle(color: AppColors.supportingText),
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(color: AppColors.navy)),
      ],
    ),
  );
}

class _ClarificationNotice extends StatelessWidget {
  const _ClarificationNotice({
    required this.title,
    required this.message,
    required this.reason,
    required this.actionLabel,
    required this.isLoading,
    required this.onRespond,
  });

  final String title;
  final String message;
  final String? reason;
  final String actionLabel;
  final bool isLoading;
  final VoidCallback? onRespond;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.peach,
        border: Border.all(color: AppColors.ochre),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_outlined, color: AppColors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.start,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.start),
          if (reason?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              strings.requestClarificationReason,
              textAlign: TextAlign.start,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(reason!, textAlign: TextAlign.start),
          ],
          if (onRespond != null) ...[
            const SizedBox(height: 12),
            AppButton(
              label: actionLabel,
              isLoading: isLoading,
              onPressed: onRespond,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportDisclaimer extends StatelessWidget {
  const _ReportDisclaimer();

  @override
  Widget build(BuildContext context) => _InfoBanner(
    icon: Icons.info_outline,
    message: AppLocalizations.of(context).requestProgressReportDisclaimer,
    color: AppColors.info,
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(message, textAlign: TextAlign.start)),
      ],
    ),
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.start,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(message, textAlign: TextAlign.start),
        const SizedBox(height: 12),
        AppButton(
          label: actionLabel,
          variant: AppButtonVariant.secondary,
          onPressed: onPressed,
        ),
      ],
    ),
  );
}

class _HistoryEntry extends StatelessWidget {
  const _HistoryEntry({
    required this.event,
    required this.needName,
    required this.dateLabel,
  });

  final ProgressHistoryEvent event;
  final String? needName;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final (icon, color) = switch (event.action) {
      'Clarification' => (Icons.campaign_outlined, AppColors.warning),
      'ClarificationSubmitted' => (Icons.reply_outlined, AppColors.info),
      'Accepted' ||
      'FullyAccepted' => (Icons.check_circle_outline, AppColors.success),
      'Rejected' || 'FullyRejected' => (Icons.cancel_outlined, AppColors.error),
      _ => (Icons.checklist_outlined, AppColors.action),
    };
    final entityLabel = switch (event.entityType) {
      'Need' => strings.requestHistoryNeed,
      'Referral' => strings.requestHistoryReferral,
      _ => strings.requestHistoryRequest,
    };
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _historyAction(strings, event),
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$entityLabel${needName == null ? '' : ' · $needName'}',
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.supportingText,
                    fontSize: 12,
                  ),
                ),
                Text(
                  dateLabel,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.supportingText,
                    fontSize: 12,
                  ),
                ),
                if (event.reason?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  Text(event.reason!, textAlign: TextAlign.start),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _historyAction(AppLocalizations strings, ProgressHistoryEvent event) {
  if (event.entityType == 'Request') {
    return switch (event.action) {
      'Submitted' => strings.requestHistorySubmitted,
      'Accepted' => strings.requestHistoryRequestAccepted,
      'Rejected' => strings.requestHistoryRequestRejected,
      'Clarification' => strings.requestHistoryClarification,
      'ClarificationSubmitted' => strings.requestHistoryClarificationSubmitted,
      'RequestClosed' => strings.requestHistoryClosed,
      'LegacyStandardMapped' => strings.requestHistoryRequestUpdated,
      _ => strings.requestHistoryUpdate,
    };
  }
  if (event.entityType == 'Need') {
    return switch (event.action) {
      'Clarification' => strings.requestHistoryClarification,
      'ClarificationSubmitted' => strings.requestHistoryClarificationSubmitted,
      'Accepted' => strings.requestHistoryAccepted,
      'Rejected' => strings.requestHistoryRejected,
      'PartiallyAccepted' => strings.requestHistoryPartiallyAccepted,
      'FullyAccepted' => strings.requestHistoryFullyAccepted,
      'FullyRejected' => strings.requestHistoryFullyRejected,
      _ => strings.requestHistoryUpdate,
    };
  }
  return switch (event.action) {
    'Assigned' => strings.requestHistoryAssigned,
    'SplitAllocated' => strings.requestHistorySplitAllocated,
    _ => strings.requestHistoryUpdate,
  };
}

String? _needNameFor(RequestProgress progress, String entityId) {
  for (final need in progress.needs) {
    if (need.id == entityId) {
      return [need.service, need.standard]
          .whereType<String>()
          .where((value) => value.trim().isNotEmpty)
          .join(' · ');
    }
  }
  return null;
}

String _actionFailureTitle(AppLocalizations strings) =>
    strings.requestClarificationFailureTitle;

String _actionFailureBody(
  AppLocalizations strings,
  RequestProgressFailureType failure,
) => switch (failure) {
  RequestProgressFailureType.stale => strings.requestClarificationStale,
  RequestProgressFailureType.invalid => strings.requestClarificationInvalid,
  RequestProgressFailureType.outcomeUnconfirmed =>
    strings.requestClarificationOutcomeUnknown,
  RequestProgressFailureType.unavailable =>
    strings.requestClarificationUnavailable,
  RequestProgressFailureType.denied => strings.requestClarificationDenied,
  _ => strings.requestClarificationUnexpected,
};

void _navigate(
  BuildContext context,
  BeneficiaryNavigationItem item,
  SessionUser user,
) {
  final route = switch (item) {
    BeneficiaryNavigationItem.home => AppRoutes.home,
    BeneficiaryNavigationItem.requests => AppRoutes.requests,
    BeneficiaryNavigationItem.account => AppRoutes.profile,
  };
  Navigator.pushReplacementNamed(context, route, arguments: user);
}
