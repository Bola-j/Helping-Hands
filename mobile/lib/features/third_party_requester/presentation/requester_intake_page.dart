import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../features/requests/domain/multi_need_request.dart';
import '../application/requester_intake_bloc.dart';
import '../domain/requester_failure.dart';
import '../domain/requester_models.dart';
import 'requester_copy.dart';
import 'requester_widgets.dart';

class RequesterIntakePage extends StatefulWidget {
  const RequesterIntakePage({super.key});
  @override
  State<RequesterIntakePage> createState() => _RequesterIntakePageState();
}

class _RequesterIntakePageState extends State<RequesterIntakePage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _description = TextEditingController();
  final _priorDescription = TextEditingController();
  final _priorQuantity = TextEditingController();
  final List<_NeedLine> _needs = [_NeedLine()];
  int _step = 0;
  bool _isFamily = false;
  bool _authority = false;
  bool _sharing = false;
  bool _needsInvalid = false;
  bool _priorHelpInvalid = false;
  bool _catalogChanged = false;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _description.dispose();
    _priorDescription.dispose();
    _priorQuantity.dispose();
    for (final line in _needs) {
      line.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = RequesterCopy.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RequesterHeader(title: copy.newRequest),
            Expanded(
              child: BlocConsumer<RequesterIntakeBloc, RequesterIntakeState>(
                listener: (context, state) {
                  if (state is RequesterIntakeSucceeded) {
                    setState(() => _step = 3);
                  }
                  if (state is RequesterIntakeEditing) {
                    final stale = _needs.any(
                      (line) =>
                          line.standardId != null &&
                          !state.catalog.any(
                            (choice) =>
                                choice.standardVersionId == line.standardId,
                          ),
                    );
                    if (stale) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        setState(() {
                          for (final line in _needs) {
                            if (line.standardId != null &&
                                !state.catalog.any(
                                  (choice) =>
                                      choice.standardVersionId ==
                                      line.standardId,
                                )) {
                              line.standardId = null;
                            }
                          }
                          _needsInvalid = true;
                          _catalogChanged = true;
                        });
                      });
                    }
                  }
                },
                builder: (context, state) {
                  if (state is RequesterCatalogLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is RequesterCatalogFailed) {
                    return RequesterStatePanel(
                      title: copy.needs,
                      message: _failureMessage(copy, state.failure),
                      onRetry: () => context.read<RequesterIntakeBloc>().add(
                        const RequesterCatalogReloaded(),
                      ),
                    );
                  }
                  if (state is RequesterIntakeSucceeded) {
                    return _success(copy, state);
                  }
                  final catalog = switch (state) {
                    RequesterIntakeEditing(:final catalog) => catalog,
                    RequesterIntakeSubmitting(:final catalog) => catalog,
                    RequesterIntakeFailed(:final catalog) => catalog,
                    _ => <CatalogChoice>[],
                  };
                  final failure = switch (state) {
                    RequesterIntakeEditing(:final failure) => failure,
                    RequesterIntakeFailed(:final failure) => failure,
                    _ => null,
                  };
                  final busy = state is RequesterIntakeSubmitting;
                  final uncertain =
                      failure == RequesterFailureType.outcomeUnconfirmed;
                  return Column(
                    children: [
                      _stepper(copy),
                      Expanded(
                        child: IgnorePointer(
                          ignoring: uncertain,
                          child: Form(
                            key: _form,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                              child: _stepBody(copy, catalog, state),
                            ),
                          ),
                        ),
                      ),
                      if (failure != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: RequesterInlineMessage(
                            text: _failureMessage(copy, failure),
                            warning: uncertain,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                        child: Row(
                          children: [
                            if (_step > 0 && _step < 3)
                              Expanded(
                                child: AppButton(
                                  label: copy.back,
                                  variant: AppButtonVariant.secondary,
                                  onPressed: busy
                                      ? null
                                      : () => setState(() => _step--),
                                ),
                              ),
                            if (_step > 0 && _step < 3)
                              const SizedBox(width: 10),
                            Expanded(
                              child: AppButton(
                                label:
                                    failure ==
                                        RequesterFailureType.sessionExpired
                                    ? copy.signIn
                                    : failure == RequesterFailureType.conflict
                                    ? copy.refreshCatalog
                                    : uncertain
                                    ? copy.retrySame
                                    : _step == 2
                                    ? copy.submit
                                    : copy.continueLabel,
                                isLoading: busy,
                                isEnabled: !busy,
                                onPressed: () {
                                  if (failure ==
                                      RequesterFailureType.sessionExpired) {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      AppRoutes.requesterSignIn,
                                    );
                                    return;
                                  }
                                  if (failure ==
                                      RequesterFailureType.conflict) {
                                    context.read<RequesterIntakeBloc>().add(
                                      const RequesterCatalogReloaded(),
                                    );
                                    return;
                                  }
                                  if (uncertain) {
                                    context.read<RequesterIntakeBloc>().add(
                                      const RequesterIntakeRetryRequested(),
                                    );
                                    return;
                                  }
                                  if (_step < 2) {
                                    if (_validateStep(copy)) {
                                      setState(() => _step++);
                                    }
                                    return;
                                  }
                                  if (!_authority || !_sharing) {
                                    setState(() {});
                                    return;
                                  }
                                  if ((_priorQuantity.text.trim().isNotEmpty ||
                                          _priorDescription.text
                                              .trim()
                                              .isNotEmpty) &&
                                      _priorDescription.text.trim().isEmpty) {
                                    setState(() => _priorHelpInvalid = true);
                                    return;
                                  }
                                  final draft = _submission(catalog);
                                  context.read<RequesterIntakeBloc>().add(
                                    RequesterIntakeSubmitted(draft),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBody(
    RequesterCopy copy,
    List<CatalogChoice> catalog,
    RequesterIntakeState state,
  ) {
    if (_step == 0) return _personStep(copy);
    if (_step == 1) return _needsStep(copy, catalog);
    return _reviewStep(copy, catalog);
  }

  Widget _personStep(RequesterCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(copy.person, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text(
        copy.intro,
        style: const TextStyle(color: AppColors.muted, height: 1.45),
      ),
      const SizedBox(height: 20),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RequesterFieldLabel(copy.personName),
            AppTextField(
              controller: _name,
              label: copy.personName,
              labelAbove: true,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  value?.trim().isNotEmpty == true ? null : copy.nameRequired,
            ),
            const SizedBox(height: 15),
            RequesterFieldLabel(copy.contact),
            AppTextField(
              controller: _contact,
              label: copy.contact,
              labelAbove: true,
              textInputAction: TextInputAction.next,
              maxLength: 500,
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.action,
              title: Text(copy.family),
              subtitle: Text(
                _isFamily
                    ? copy.arabic
                          ? 'الطلب يتضمن أفراد أسرة.'
                          : 'This request is for a household.'
                    : copy.individual,
              ),
              value: _isFamily,
              onChanged: (value) => setState(() => _isFamily = value),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      RequesterFieldLabel(copy.situation),
      AppTextField(
        controller: _description,
        label: copy.situation,
        hintText: copy.situationHint,
        labelAbove: true,
        minLines: 4,
        maxLines: 6,
        maxLength: 4000,
        validator: (value) =>
            value?.trim().isNotEmpty == true ? null : copy.genericError,
      ),
    ],
  );

  Widget _needsStep(RequesterCopy copy, List<CatalogChoice> catalog) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(copy.needs, style: Theme.of(context).textTheme.headlineSmall),
      Text(copy.situationHint, style: const TextStyle(color: AppColors.muted)),
      if (_catalogChanged)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: RequesterInlineMessage(
            text: copy.catalogChanged,
            warning: true,
          ),
        ),
      const SizedBox(height: 12),
      for (var index = 0; index < _needs.length; index++)
        _needCard(copy, catalog, index),
      TextButton.icon(
        onPressed: catalog.isEmpty
            ? null
            : () => setState(() => _needs.add(_NeedLine())),
        icon: const Icon(Icons.add_circle_outline, size: 20),
        label: Text(copy.addNeed),
        style: TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
        ),
      ),
      if (_needsInvalid)
        RequesterInlineMessage(text: copy.noNeeds, warning: true),
      const SizedBox(height: 8),
      RequesterSectionTitle(copy.priorHelp),
      Text(copy.priorHelpHint, style: const TextStyle(color: AppColors.muted)),
      const SizedBox(height: 10),
      AppTextField(
        controller: _priorDescription,
        label: copy.priorHelp,
        labelAbove: true,
        minLines: 3,
        maxLines: 5,
        maxLength: 4000,
      ),
      const SizedBox(height: 12),
      AppTextField(
        controller: _priorQuantity,
        label: copy.priorHelpQuantity,
        labelAbove: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        validator: (value) =>
            value == null || value.trim().isEmpty || num.tryParse(value) != null
            ? null
            : copy.genericError,
      ),
      if (_priorHelpInvalid)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: RequesterInlineMessage(text: copy.genericError, warning: true),
        ),
    ],
  );

  Widget _needCard(RequesterCopy copy, List<CatalogChoice> catalog, int index) {
    final line = _needs[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${copy.needs} ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (_needs.length > 1)
                  IconButton(
                    tooltip: copy.remove,
                    onPressed: () => setState(() {
                      _needs.removeAt(index).dispose();
                    }),
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 21,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
            DropdownButtonFormField<String>(
              initialValue: line.standardId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: copy.selectService,
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: catalog
                  .map(
                    (choice) => DropdownMenuItem(
                      value: choice.standardVersionId,
                      child: Text(
                        '${choice.serviceName} · ${choice.standardName}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => line.standardId = value),
              validator: (value) => value == null ? copy.selectService : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: line.quantity,
              label: copy.quantity,
              labelAbove: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
              validator: (value) {
                final amount = num.tryParse(value?.trim() ?? '');
                return amount != null && amount > 0 && amount < 1000000000000000
                    ? null
                    : copy.genericError;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewStep(RequesterCopy copy, List<CatalogChoice> catalog) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(copy.review, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(copy.reviewHint, style: const TextStyle(color: AppColors.muted)),
      const SizedBox(height: 16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _reviewLine(copy.personName, _name.text),
            _reviewLine(
              copy.contact,
              _contact.text.isEmpty ? '—' : _contact.text,
            ),
            _reviewLine(copy.status, _isFamily ? copy.family : copy.individual),
            const Divider(height: 24),
            Text(
              copy.situation,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(_description.text),
            const Divider(height: 24),
            Text(
              copy.needs,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            for (final line in _needs)
              _reviewLine(
                _choiceLabel(line.standardId, catalog),
                line.quantity.text,
              ),
            if (_priorDescription.text.trim().isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                copy.priorHelp,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(_priorDescription.text),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        controlAffinity: ListTileControlAffinity.leading,
        value: _authority,
        onChanged: (value) => setState(() => _authority = value ?? false),
        title: Text(copy.authority, style: const TextStyle(height: 1.4)),
      ),
      CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        controlAffinity: ListTileControlAffinity.leading,
        value: _sharing,
        onChanged: (value) => setState(() => _sharing = value ?? false),
        title: Text(copy.sharing, style: const TextStyle(height: 1.4)),
      ),
      if (!_authority || !_sharing)
        RequesterInlineMessage(text: copy.consentRequired, warning: true),
    ],
  );

  Widget _stepper(RequesterCopy copy) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
    child: Row(
      children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _step >= i ? AppColors.action : AppColors.line,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: _step >= i ? AppColors.white : AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (i < 2)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: _step > i ? AppColors.action : AppColors.line,
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _success(
    RequesterCopy copy,
    RequesterIntakeSucceeded state,
  ) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const RequesterHeroIcon(icon: Icons.check_circle_outline),
        const SizedBox(height: 22),
        Text(
          copy.receipt,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          copy.receiptHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.4),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            children: [
              Text(
                copy.reference,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 6),
              SelectableText(
                state.receipt.reference,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.action,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (_priorDescription.text.trim().isNotEmpty) ...[
          if (state.evidenceName != null)
            RequesterInlineMessage(
              text: '${copy.evidenceAttached}: ${state.evidenceName}',
              warning: true,
            )
          else if (state.evidenceFailure ==
              RequesterFailureType.outcomeUnconfirmed)
            RequesterInlineMessage(text: copy.uncertain, warning: true)
          else ...[
            if (state.evidenceFailure != null)
              RequesterInlineMessage(
                text: state.evidenceFailure == RequesterFailureType.unavailable
                    ? copy.serviceUnavailable
                    : copy.evidenceFailed,
              ),
            const SizedBox(height: 10),
            AppButton(
              label: copy.addPriorEvidence,
              isLoading: state.evidenceUploading,
              onPressed: state.evidenceUploading
                  ? null
                  : () => _pickEvidence(copy),
            ),
          ],
          const SizedBox(height: 12),
        ],
        AppButton(
          label: copy.requests,
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.requesterHome,
            (_) => false,
          ),
        ),
      ],
    ),
  );

  Future<void> _pickEvidence(RequesterCopy copy) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(copy.evidenceTooLarge)));
      return;
    }
    final mediaType = switch (file.extension?.toLowerCase()) {
      'pdf' => 'application/pdf',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      _ => null,
    };
    if (mediaType == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(copy.evidenceType)));
      return;
    }
    if (!mounted) return;
    context.read<RequesterIntakeBloc>().add(
      RequesterPriorHelpEvidenceUploaded(
        fileName: file.name,
        mediaType: mediaType,
        bytes: bytes,
      ),
    );
  }

  bool _validateStep(RequesterCopy copy) {
    if (_step == 0) return _form.currentState?.validate() ?? false;
    if (_step == 1) {
      final valid = _form.currentState?.validate() ?? false;
      if (_needs.isEmpty) {
        setState(() => _needsInvalid = true);
        return false;
      }
      final ids = _needs
          .map((line) => line.standardId)
          .whereType<String>()
          .toList();
      final needsValid =
          ids.length == ids.toSet().length && ids.length == _needs.length;
      setState(() {
        _needsInvalid = !needsValid;
        _priorHelpInvalid =
            (_priorQuantity.text.trim().isNotEmpty ||
                _priorDescription.text.trim().isNotEmpty) &&
            _priorDescription.text.trim().isEmpty;
      });
      return valid && needsValid && !_priorHelpInvalid;
    }
    return true;
  }

  RequesterIntakeSubmission _submission(List<CatalogChoice> catalog) =>
      RequesterIntakeSubmission(
        displayName: _name.text,
        contactDetails: _contact.text,
        isFamily: _isFamily,
        description: _description.text,
        authorityConfirmed: _authority,
        sharingAgreed: _sharing,
        needs: _needs
            .map(
              (line) => RequesterNeedSelection(
                standardVersionId: line.standardId!,
                quantity: num.parse(line.quantity.text.trim()),
              ),
            )
            .toList(),
        priorHelpDescription: _priorDescription.text,
        priorHelpQuantity: num.tryParse(_priorQuantity.text.trim()),
      );

  Widget _reviewLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
  String _choiceLabel(String? id, List<CatalogChoice> catalog) {
    if (id == null) return '—';
    final found = catalog.where((item) => item.standardVersionId == id);
    return found.isEmpty
        ? id
        : '${found.first.serviceName} · ${found.first.standardName}';
  }
}

class _NeedLine {
  String? standardId;
  final quantity = TextEditingController(text: '1');
  void dispose() => quantity.dispose();
}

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
