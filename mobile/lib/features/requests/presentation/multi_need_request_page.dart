import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/localized_values.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_screen_header.dart';
import '../../../features/auth/domain/beneficiary_profile_hint.dart';
import '../../../features/auth/domain/session_user.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/multi_need_bloc.dart';
import '../domain/beneficiary_request.dart';
import '../domain/multi_need_request.dart';

class MultiNeedRequestPage extends StatelessWidget {
  const MultiNeedRequestPage({required this.user, this.profileHint, super.key});
  final SessionUser user;
  final BeneficiaryProfileHint? profileHint;

  @override
  Widget build(BuildContext context) =>
      BlocListener<MultiNeedBloc, MultiNeedState>(
        listenWhen: (_, state) =>
            state is MultiNeedLoadFailed &&
                state.failure == MultiNeedFailureType.sessionExpired ||
            state is MultiNeedSubmitFailed &&
                state.failure == MultiNeedFailureType.sessionExpired,
        listener: (context, _) => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.sessionExpired,
          (route) => route.isFirst,
        ),
        child: BlocBuilder<MultiNeedBloc, MultiNeedState>(
          builder: (context, state) => switch (state) {
            MultiNeedLoading() => _progress(context, false),
            MultiNeedLoadFailed(:final failure) => _loadFailure(
              context,
              failure,
            ),
            MultiNeedSubmitting() => _progress(context, true),
            MultiNeedSucceeded(:final request) => _success(context, request),
            MultiNeedSubmitFailed(:final failure, :final draft) => _failed(
              context,
              failure,
              draft,
            ),
            MultiNeedEditing() => _editor(context, state),
          },
        ),
      );

  Widget _editor(BuildContext context, MultiNeedEditing state) {
    final strings = AppLocalizations.of(context);
    final step = state.step;
    final onCatalog = step == MultiNeedStep.catalog;
    final onQuantity = step == MultiNeedStep.quantities;
    final onReview = step == MultiNeedStep.review;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const FlowScreenHeader(),
            _steps(context, step),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
                children: [
                  Text(
                    onCatalog
                        ? strings.multiNeedTitle
                        : onQuantity
                        ? strings.multiNeedSelected
                        : onReview
                        ? strings.multiNeedReview
                        : strings.confirmRequestTitle,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 22,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    onCatalog
                        ? strings.multiNeedSubtitle
                        : strings.confirmRequestSubtitle,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: AppColors.supportingText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  if (state.failure != null)
                    _notice(
                      _failureText(strings, state.failure!),
                      AppColors.warningBackground,
                      AppColors.warningText,
                    ),
                  if (onCatalog) ..._catalogList(context, state),
                  if (onQuantity) ..._quantityList(context, state),
                  if (onReview || step == MultiNeedStep.confirmation)
                    ..._review(
                      context,
                      state,
                      showConfirmations: step == MultiNeedStep.confirmation,
                    ),
                ],
              ),
            ),
            if (onCatalog ||
                onQuantity ||
                onReview ||
                step == MultiNeedStep.confirmation)
              _footer(context, state),
          ],
        ),
      ),
    );
  }

  List<Widget> _catalogList(BuildContext context, MultiNeedEditing state) {
    final strings = AppLocalizations.of(context);
    if (state.catalog.isEmpty) {
      return [
        _notice(
          strings.multiNeedCatalogEmpty,
          AppColors.scopeSurface,
          AppColors.navy,
        ),
      ];
    }
    final List<Widget> cards = state.catalog.map<Widget>((choice) {
      final selected = state.lines.any(
        (line) => line.choice.standardVersionId == choice.standardVersionId,
      );
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: AppCard(
          selected: selected,
          onTap: () {
            if (selected || state.lines.length < 50) {
              context.read<MultiNeedBloc>().add(MultiNeedChoiceToggled(choice));
            }
          },
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_box : Icons.check_box_outline_blank,
                color: selected ? AppColors.teal : AppColors.border,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      choice.standardName,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      choice.serviceName,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: AppColors.supportingText,
                        fontSize: 13,
                      ),
                    ),
                    if (choice.components.isNotEmpty)
                      Text(
                        choice.components
                            .map((c) => '${c.name}: ${c.quantity} ${c.unit}')
                            .join(' · '),
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: AppColors.supportingText,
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
    }).toList();
    if (state.lines.isEmpty) {
      cards.add(
        _notice(
          strings.multiNeedNoSelection,
          AppColors.scopeSurface,
          AppColors.navy,
        ),
      );
    }
    if (state.lines.length == 50) {
      cards.add(
        _notice(strings.multiNeedLimit, AppColors.scopeSurface, AppColors.navy),
      );
    }
    return cards;
  }

  List<Widget> _quantityList(BuildContext context, MultiNeedEditing state) {
    final strings = AppLocalizations.of(context);
    return [
      if (state.catalogOutdated)
        _notice(
          strings.multiNeedCatalogStale,
          AppColors.warningBackground,
          AppColors.warningText,
        ),
      if (state.lines.isNotEmpty && !_quantitiesValid(state.lines))
        _notice(
          strings.multiNeedInvalidLine,
          AppColors.warningBackground,
          AppColors.warningText,
        ),
      ...state.lines.map(
        (line) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        line.choice.standardName,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: strings.multiNeedRemove,
                      onPressed: () => context.read<MultiNeedBloc>().add(
                        MultiNeedLineRemoved(line.choice.standardVersionId),
                      ),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.supportingText,
                      ),
                    ),
                  ],
                ),
                Text(
                  line.choice.components
                      .map((c) => '${c.name}: ${c.quantity} ${c.unit}')
                      .join(' · '),
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.supportingText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: ValueKey('qty-${line.choice.standardVersionId}'),
                  initialValue: line.quantity,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textDirection: TextDirection.ltr,
                  textAlign: ltrTextAlignForLocale(context),
                  decoration: InputDecoration(
                    labelText: strings.multiNeedQuantity,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) => context.read<MultiNeedBloc>().add(
                    MultiNeedQuantityChanged(
                      line.choice.standardVersionId,
                      value,
                    ),
                  ),
                ),
                if (!state.catalog.any(
                  (c) => c.standardVersionId == line.choice.standardVersionId,
                )) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<CatalogChoice>(
                    decoration: InputDecoration(
                      labelText: strings.multiNeedRefreshCatalog,
                    ),
                    items: state.catalog
                        .where(
                          (c) => !state.lines.any(
                            (other) =>
                                other.choice.standardVersionId ==
                                c.standardVersionId,
                          ),
                        )
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              '${c.standardName} · ${c.serviceName}',
                              textAlign: TextAlign.start,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (choice) {
                      if (choice != null) {
                        context.read<MultiNeedBloc>().add(
                          MultiNeedLineReplaced(
                            line.choice.standardVersionId,
                            choice,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      if (state.lines.isEmpty)
        _notice(
          strings.multiNeedNoSelection,
          AppColors.scopeSurface,
          AppColors.navy,
        ),
    ];
  }

  List<Widget> _review(
    BuildContext context,
    MultiNeedEditing state, {
    required bool showConfirmations,
  }) {
    final strings = AppLocalizations.of(context);
    return [
      if (state.catalogOutdated)
        _notice(
          strings.multiNeedCatalogStale,
          AppColors.warningBackground,
          AppColors.warningText,
        ),
      const SizedBox(height: 14),
      ...state.lines.map(
        (line) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${line.choice.standardName}\n${line.choice.components.map((c) => '${c.name}: ${c.quantity} ${c.unit}').join(' · ')}',
                    textAlign: TextAlign.start,
                    style: const TextStyle(color: AppColors.navy, height: 1.4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  line.quantity,
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: state.description,
        maxLength: 4000,
        maxLines: 3,
        textAlign: TextAlign.start,
        decoration: InputDecoration(
          labelText: strings.multiNeedDescription,
          hintText: strings.multiNeedDescriptionHint,
          border: const OutlineInputBorder(),
        ),
        onChanged: (value) => context.read<MultiNeedBloc>().add(
          MultiNeedDescriptionChanged(value),
        ),
      ),
      if (state.description.trim().isEmpty)
        _notice(
          strings.multiNeedDescriptionRequired,
          AppColors.scopeSurface,
          AppColors.navy,
        ),
      if (showConfirmations) ...[
        const SizedBox(height: 12),
        CheckboxListTile(
          value: state.authority,
          onChanged: (v) => context.read<MultiNeedBloc>().add(
            MultiNeedAuthorityChanged(v ?? false),
          ),
          title: Text(
            strings.multiNeedConfirmAuthority,
            textAlign: TextAlign.start,
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        CheckboxListTile(
          value: state.sharing,
          onChanged: (v) => context.read<MultiNeedBloc>().add(
            MultiNeedSharingChanged(v ?? false),
          ),
          title: Text(
            strings.multiNeedConfirmSharing,
            textAlign: TextAlign.start,
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
      if (state.failure == MultiNeedFailureType.invalidInput)
        _notice(
          strings.multiNeedInvalidLine,
          AppColors.warningBackground,
          AppColors.warningText,
        ),
      if (showConfirmations && (!state.authority || !state.sharing))
        _notice(
          strings.multiNeedConfirmationsRequired,
          AppColors.scopeSurface,
          AppColors.navy,
        ),
    ];
  }

  Widget _footer(BuildContext context, MultiNeedEditing state) {
    final strings = AppLocalizations.of(context);
    final step = state.step;
    final enabled = switch (step) {
      MultiNeedStep.catalog => state.lines.isNotEmpty,
      MultiNeedStep.quantities =>
        _quantitiesValid(state.lines) && !state.catalogOutdated,
      MultiNeedStep.review => state.description.trim().isNotEmpty,
      MultiNeedStep.confirmation =>
        state.authority && state.sharing && !state.catalogOutdated,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.catalogOutdated)
            AppButton(
              label: strings.multiNeedRefreshCatalog,
              onPressed: () => context.read<MultiNeedBloc>().add(
                const MultiNeedCatalogRetry(),
              ),
              variant: AppButtonVariant.secondary,
            ),
          if (state.catalogOutdated) const SizedBox(height: 8),
          if (state.failure != null && !state.catalogOutdated)
            AppButton(
              label: strings.multiNeedRefreshCatalog,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.read<MultiNeedBloc>().add(
                const MultiNeedCatalogRetry(),
              ),
            ),
          if (state.failure != null && !state.catalogOutdated)
            const SizedBox(height: 8),
          AppButton(
            label: step == MultiNeedStep.confirmation
                ? strings.multiNeedSubmit
                : strings.multiNeedContinue,
            isEnabled: enabled,
            onPressed: () {
              if (!enabled) return;
              if (step == MultiNeedStep.confirmation) {
                context.read<MultiNeedBloc>().add(
                  MultiNeedSubmitRequested(profileHint),
                );
              } else {
                context.read<MultiNeedBloc>().add(
                  const MultiNeedStepAdvanced(),
                );
              }
            },
          ),
          if (step != MultiNeedStep.catalog)
            TextButton(
              onPressed: () =>
                  context.read<MultiNeedBloc>().add(const MultiNeedStepBack()),
              child: Text(strings.back),
            ),
        ],
      ),
    );
  }

  Widget _steps(BuildContext context, MultiNeedStep step) {
    final s = AppLocalizations.of(context);
    final labels = [
      s.multiNeedCatalog,
      s.multiNeedQuantities,
      s.multiNeedReview,
    ];
    final active = switch (step) {
      MultiNeedStep.catalog => 0,
      MultiNeedStep.quantities => 1,
      MultiNeedStep.review || MultiNeedStep.confirmation => 2,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: List.generate(labels.length, (i) {
          final color = i == active ? AppColors.teal : AppColors.white;
          return Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: i == 2 ? 0 : 8),
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${i + 1}. ${labels[i]}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: i == active
                        ? AppColors.white
                        : AppColors.supportingText,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  bool _quantitiesValid(List<NeedDraft> lines) =>
      lines.isNotEmpty &&
      lines.length <= 50 &&
      lines.every((line) {
        final q = line.parsedQuantity;
        return q != null &&
            q > 0 &&
            q < 1000000000000000 &&
            q * 1000 == (q * 1000).round();
      });
  Widget _notice(String text, Color background, Color foreground) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      textAlign: TextAlign.start,
      style: TextStyle(color: foreground, height: 1.4),
    ),
  );

  Widget _progress(BuildContext context, bool submitting) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            const FlowScreenHeader(showBack: false),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: AppColors.teal),
                    const SizedBox(height: 20),
                    Text(
                      submitting
                          ? s.multiNeedProgress
                          : s.multiNeedCatalogUnavailable,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      submitting ? s.multiNeedWait : '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.supportingText),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _loadFailure(BuildContext context, MultiNeedFailureType failure) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FlowScreenHeader(),
              const Spacer(),
              _notice(
                _failureText(s, failure),
                AppColors.warningBackground,
                AppColors.warningText,
              ),
              const SizedBox(height: 16),
              AppButton(
                label: s.multiNeedTryAgain,
                onPressed: () => context.read<MultiNeedBloc>().add(
                  const MultiNeedCatalogRetry(),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _failed(
    BuildContext context,
    MultiNeedFailureType failure,
    MultiNeedEditing draft,
  ) {
    final s = AppLocalizations.of(context);
    final unknown = failure == MultiNeedFailureType.outcomeUnconfirmed;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FlowScreenHeader(),
              const Spacer(),
              Icon(
                unknown ? Icons.info_outline : Icons.error_outline,
                color: AppColors.warningText,
                size: 32,
              ),
              const SizedBox(height: 16),
              Text(
                unknown ? s.multiNeedOutcomeUnknown : _failureText(s, failure),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: s.multiNeedGoRequests,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.requests,
                  (route) => route.isFirst,
                  arguments: user,
                ),
              ),
              if (!unknown)
                TextButton(
                  onPressed: () => context.read<MultiNeedBloc>().add(
                    MultiNeedRestoreDraft(draft),
                  ),
                  child: Text(s.back),
                ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _success(BuildContext context, BeneficiaryRequest request) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FlowScreenHeader(showBack: false),
              const Spacer(),
              const Icon(Icons.check_circle, color: AppColors.teal, size: 40),
              const SizedBox(height: 18),
              Text(
                s.multiNeedSuccess,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(s.multiNeedReference, textAlign: TextAlign.start),
                    Text(
                      request.reference,
                      textDirection: TextDirection.ltr,
                      textAlign: ltrTextAlignForLocale(context),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Divider(),
                    Text(
                      '${s.multiNeedStatus}: ${_requestStatus(s, request.status)}',
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppButton(
                label: s.multiNeedGoRequests,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.requests,
                  (route) => route.isFirst,
                  arguments: user,
                ),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: s.backToHome,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.home,
                  (route) => route.isFirst,
                  arguments: user,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _requestStatus(AppLocalizations s, String status) => switch (status) {
    'Submitted' => s.requestStatusSubmitted,
    'Open' => s.requestStatusOpen,
    'InReview' => s.requestStatusInReview,
    'ClarificationRequested' => s.requestStatusClarification,
    'Accepted' => s.requestStatusAccepted,
    'Rejected' => s.requestStatusRejected,
    'FullyAccepted' => s.requestStatusFullyAccepted,
    'PartiallyAccepted' => s.requestStatusPartiallyAccepted,
    'FullyRejected' => s.requestStatusFullyRejected,
    'Closed' => s.requestStatusCompleted,
    _ => s.requestStatusUnknown(status),
  };

  String _failureText(AppLocalizations s, MultiNeedFailureType f) =>
      switch (f) {
        MultiNeedFailureType.invalidInput => s.multiNeedInvalidLine,
        MultiNeedFailureType.sessionExpired => s.signInExpired,
        MultiNeedFailureType.denied => s.multiNeedDenied,
        MultiNeedFailureType.profileUnavailable => s.multiNeedProfileMissing,
        MultiNeedFailureType.staleCatalog ||
        MultiNeedFailureType.conflict => s.multiNeedCatalogStale,
        MultiNeedFailureType.outcomeUnconfirmed => s.multiNeedOutcomeUnknown,
        MultiNeedFailureType.unavailable => s.multiNeedUnavailable,
        MultiNeedFailureType.unexpected => s.multiNeedFailure,
      };
}
