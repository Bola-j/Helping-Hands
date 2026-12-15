import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/application/third_party_requester_session_bloc.dart';
import '../application/requester_workspace_bloc.dart';
import '../domain/requester_failure.dart';
import '../domain/requester_models.dart';
import 'requester_copy.dart';
import 'requester_widgets.dart';

class RequesterHomePage extends StatelessWidget {
  const RequesterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = RequesterCopy.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RequesterHeader(
              title: copy.requests,
              action: IconButton(
                tooltip: copy.signOut,
                onPressed: () {
                  context.read<ThirdPartyRequesterSessionBloc>().add(
                    const RequesterSignOutRequested(),
                  );
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.welcome,
                    (_) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded, size: 21),
              ),
            ),
            Expanded(
              child:
                  BlocBuilder<RequesterWorkspaceBloc, RequesterWorkspaceState>(
                    builder: (context, state) {
                      if (state is RequesterWorkspaceLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is RequesterWorkspaceFailed) {
                        return RequesterStatePanel(
                          title: copy.requests,
                          message: _failureMessage(copy, state.failure),
                          actionLabel:
                              state.failure ==
                                  RequesterFailureType.sessionExpired
                              ? copy.signIn
                              : null,
                          onRetry: () {
                            if (state.failure ==
                                RequesterFailureType.sessionExpired) {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.requesterSignIn,
                              );
                            } else {
                              context.read<RequesterWorkspaceBloc>().add(
                                const RequesterRequestsOpened(),
                              );
                            }
                          },
                        );
                      }
                      if (state is! RequesterRequestsLoaded) {
                        return const SizedBox.shrink();
                      }
                      return RefreshIndicator(
                        onRefresh: () async => context
                            .read<RequesterWorkspaceBloc>()
                            .add(const RequesterWorkspaceRefreshed()),
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                              sliver: SliverToBoxAdapter(child: _intro(copy)),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: AppButton(
                                  label: copy.newRequest,
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.requesterIntake,
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                22,
                                20,
                                12,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        copy.requests,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      '${state.page.items.length}',
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (state.page.items.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: _empty(copy),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  24,
                                ),
                                sliver: SliverList.separated(
                                  itemCount: state.page.items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) => _requestCard(
                                    context,
                                    copy,
                                    state.page.items[index],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro(RequesterCopy copy) => AppCard(
    backgroundColor: AppColors.peach,
    padding: const EdgeInsets.all(18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.handshake_outlined, color: AppColors.action, size: 26),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                copy.welcome,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                copy.requestsIntro,
                style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _requestCard(
    BuildContext context,
    RequesterCopy copy,
    RequesterRequestSummary request,
  ) => Semantics(
    button: true,
    label:
        '${request.reference}, ${requesterStatusLabel(copy, request.status)}',
    child: AppCard(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.requesterProgress,
        arguments: request.id,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.reference,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.action,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 21),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.peach,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                requesterStatusLabel(copy, request.status),
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          if (request.createdAt != null) ...[
            const SizedBox(height: 9),
            Text(
              _date(request.createdAt!, copy),
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _empty(RequesterCopy copy) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: AppColors.sage),
          const SizedBox(height: 12),
          Text(
            copy.emptyRequests,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 6),
          Text(
            copy.emptyRequestsHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

class RequesterProgressPage extends StatelessWidget {
  const RequesterProgressPage({required this.requestId, super.key});
  final String requestId;
  @override
  Widget build(BuildContext context) {
    final copy = RequesterCopy.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RequesterHeader(title: copy.progress),
            Expanded(
              child:
                  BlocConsumer<RequesterWorkspaceBloc, RequesterWorkspaceState>(
                    listener: (context, state) {
                      if (state is RequesterProgressLoaded &&
                          state.feedbackSent) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(copy.feedbackSent)),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is RequesterWorkspaceLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is RequesterWorkspaceFailed) {
                        return RequesterStatePanel(
                          title: copy.progress,
                          message: _failureMessage(copy, state.failure),
                          actionLabel:
                              state.failure ==
                                  RequesterFailureType.sessionExpired
                              ? copy.signIn
                              : null,
                          onRetry: () {
                            if (state.failure ==
                                RequesterFailureType.sessionExpired) {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.requesterSignIn,
                              );
                            } else {
                              context.read<RequesterWorkspaceBloc>().add(
                                RequesterProgressOpened(requestId),
                              );
                            }
                          },
                        );
                      }
                      if (state is! RequesterProgressLoaded) {
                        return const SizedBox.shrink();
                      }
                      return RefreshIndicator(
                        onRefresh: () async => context
                            .read<RequesterWorkspaceBloc>()
                            .add(RequesterProgressOpened(requestId)),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                          children: [
                            AppCard(
                              backgroundColor: AppColors.peach,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.progress.request.reference,
                                    textDirection: TextDirection.ltr,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.action,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        size: 10,
                                        color: AppColors.success,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        requesterStatusLabel(
                                          copy,
                                          state.progress.request.status,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 13),
                                  Text(
                                    state.progress.request.description,
                                    style: const TextStyle(height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                            RequesterSectionTitle(copy.needsLabel),
                            for (final need in state.progress.needs)
                              AppCard(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            need.serviceName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            need.standardName,
                                            style: const TextStyle(
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${need.quantity}',
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      requesterStatusLabel(copy, need.status),
                                      style: const TextStyle(
                                        color: AppColors.action,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (state.progress.priorHelp.isNotEmpty) ...[
                              RequesterSectionTitle(copy.priorHelp),
                              AppCard(
                                child: Text(
                                  state
                                          .progress
                                          .priorHelp['priorHelpDescription']
                                          ?.toString() ??
                                      '—',
                                ),
                              ),
                            ],
                            RequesterSectionTitle(copy.reportedOutcomes),
                            if (state.progress.reports.isEmpty)
                              AppCard(
                                child: Text(
                                  copy.noHistory,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                  ),
                                ),
                              )
                            else
                              for (final report in state.progress.reports)
                                _reportCard(
                                  context,
                                  copy,
                                  state.progress.request,
                                  report,
                                  state.feedbackSending,
                                ),
                            RequesterSectionTitle(copy.history),
                            if (state.progress.history.isEmpty)
                              AppCard(
                                child: Text(
                                  copy.noHistory,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                  ),
                                ),
                              )
                            else
                              for (final event in state.progress.history)
                                _historyRow(event, copy),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportCard(
    BuildContext context,
    RequesterCopy copy,
    RequesterProgressRecord request,
    RequesterReport report,
    bool busy,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  report.reference,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                requesterStatusLabel(copy, report.status),
                style: const TextStyle(
                  color: AppColors.action,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(report.description, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 7),
          Text(
            '${report.organization} · ${report.reportedQuantity}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 7),
          Text(
            copy.reportDisclaimer,
            style: const TextStyle(
              color: AppColors.warning,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (!stateFeedbackExists(context, report.id)) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => _sendFeedback(
                          context,
                          copy,
                          request,
                          report,
                          'Confirmed',
                        ),
                  child: Text(copy.confirmReport),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => _dispute(context, copy, request, report),
                  child: Text(copy.disputeReport),
                ),
              ],
            ),
          ] else if (report.hasOpenDispute)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Text(
                copy.disputeReport,
                style: const TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  bool stateFeedbackExists(BuildContext context, String outcomeId) {
    final state = context.read<RequesterWorkspaceBloc>().state;
    return state is RequesterProgressLoaded &&
        state.progress.feedback.any((item) => item.outcomeId == outcomeId);
  }

  Future<void> _dispute(
    BuildContext context,
    RequesterCopy copy,
    RequesterProgressRecord request,
    RequesterReport report,
  ) async {
    final reason = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.disputeReport),
        content: TextField(
          controller: reason,
          minLines: 3,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: copy.disputeReason,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(copy.back),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, reason.text.trim()),
            child: Text(copy.sendFeedback),
          ),
        ],
      ),
    );
    reason.dispose();
    if (result == null || result.isEmpty || !context.mounted) return;
    _sendFeedback(context, copy, request, report, 'Disputed', reason: result);
  }

  void _sendFeedback(
    BuildContext context,
    RequesterCopy copy,
    RequesterProgressRecord request,
    RequesterReport report,
    String choice, {
    String? reason,
  }) => context.read<RequesterWorkspaceBloc>().add(
    RequesterFeedbackSent(
      requestId: request.id,
      outcomeId: report.id,
      choice: choice,
      reason: reason,
      version: request.version,
    ),
  );

  Widget _historyRow(RequesterHistoryEvent event, RequesterCopy copy) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.history, size: 19, color: AppColors.sage),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.action,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (event.occurredAt != null)
                      Text(
                        _date(event.occurredAt!, copy),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

String _date(DateTime date, RequesterCopy copy) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
String _failureMessage(RequesterCopy copy, RequesterFailureType failure) =>
    switch (failure) {
      RequesterFailureType.invalidInput => copy.genericError,
      RequesterFailureType.sessionExpired => copy.sessionExpired,
      RequesterFailureType.denied => copy.denied,
      RequesterFailureType.notFound => copy.notFound,
      RequesterFailureType.conflict => copy.conflict,
      RequesterFailureType.unavailable => copy.serviceUnavailable,
      RequesterFailureType.outcomeUnconfirmed => copy.uncertain,
      RequesterFailureType.unexpected => copy.genericError,
    };
