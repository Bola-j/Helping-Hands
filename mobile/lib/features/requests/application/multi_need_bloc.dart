import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/domain/beneficiary_profile_hint.dart';
import '../domain/beneficiary_request.dart';
import '../domain/multi_need_request.dart';

enum MultiNeedStep { catalog, quantities, review, confirmation }

sealed class MultiNeedEvent {
  const MultiNeedEvent();
}

final class MultiNeedCatalogRequested extends MultiNeedEvent {
  const MultiNeedCatalogRequested();
}

final class MultiNeedCatalogRetry extends MultiNeedEvent {
  const MultiNeedCatalogRetry();
}

final class MultiNeedChoiceToggled extends MultiNeedEvent {
  const MultiNeedChoiceToggled(this.choice);
  final CatalogChoice choice;
}

final class MultiNeedLineRemoved extends MultiNeedEvent {
  const MultiNeedLineRemoved(this.id);
  final String id;
}

final class MultiNeedLineReplaced extends MultiNeedEvent {
  const MultiNeedLineReplaced(this.oldId, this.choice);
  final String oldId;
  final CatalogChoice choice;
}

final class MultiNeedQuantityChanged extends MultiNeedEvent {
  const MultiNeedQuantityChanged(this.id, this.quantity);
  final String id, quantity;
}

final class MultiNeedDescriptionChanged extends MultiNeedEvent {
  const MultiNeedDescriptionChanged(this.description);
  final String description;
}

final class MultiNeedStepAdvanced extends MultiNeedEvent {
  const MultiNeedStepAdvanced();
}

final class MultiNeedStepBack extends MultiNeedEvent {
  const MultiNeedStepBack();
}

final class MultiNeedAuthorityChanged extends MultiNeedEvent {
  const MultiNeedAuthorityChanged(this.value);
  final bool value;
}

final class MultiNeedSharingChanged extends MultiNeedEvent {
  const MultiNeedSharingChanged(this.value);
  final bool value;
}

final class MultiNeedSubmitRequested extends MultiNeedEvent {
  const MultiNeedSubmitRequested(this.profileHint);
  final BeneficiaryProfileHint? profileHint;
}

final class MultiNeedRestoreDraft extends MultiNeedEvent {
  const MultiNeedRestoreDraft(this.draft);
  final MultiNeedEditing draft;
}

sealed class MultiNeedState {
  const MultiNeedState();
}

final class MultiNeedLoading extends MultiNeedState {
  const MultiNeedLoading();
}

final class MultiNeedLoadFailed extends MultiNeedState {
  const MultiNeedLoadFailed(this.failure);
  final MultiNeedFailureType failure;
}

final class MultiNeedEditing extends MultiNeedState {
  const MultiNeedEditing({
    required this.catalog,
    required this.lines,
    required this.step,
    required this.description,
    required this.authority,
    required this.sharing,
    this.failure,
    this.catalogOutdated = false,
  });
  final List<CatalogChoice> catalog;
  final List<NeedDraft> lines;
  final MultiNeedStep step;
  final String description;
  final bool authority, sharing, catalogOutdated;
  final MultiNeedFailureType? failure;
  MultiNeedEditing copyWith({
    List<CatalogChoice>? catalog,
    List<NeedDraft>? lines,
    MultiNeedStep? step,
    String? description,
    bool? authority,
    bool? sharing,
    MultiNeedFailureType? failure,
    bool clearFailure = false,
    bool? catalogOutdated,
  }) => MultiNeedEditing(
    catalog: catalog ?? this.catalog,
    lines: lines ?? this.lines,
    step: step ?? this.step,
    description: description ?? this.description,
    authority: authority ?? this.authority,
    sharing: sharing ?? this.sharing,
    failure: clearFailure ? null : failure ?? this.failure,
    catalogOutdated: catalogOutdated ?? this.catalogOutdated,
  );
}

final class MultiNeedSubmitting extends MultiNeedState {
  const MultiNeedSubmitting();
}

final class MultiNeedSucceeded extends MultiNeedState {
  const MultiNeedSucceeded(this.request);
  final BeneficiaryRequest request;
}

final class MultiNeedSubmitFailed extends MultiNeedState {
  const MultiNeedSubmitFailed(this.failure, this.draft);
  final MultiNeedFailureType failure;
  final MultiNeedEditing draft;
}

class MultiNeedBloc extends Bloc<MultiNeedEvent, MultiNeedState> {
  MultiNeedBloc(this._repository) : super(const MultiNeedLoading()) {
    on<MultiNeedCatalogRequested>(_load);
    on<MultiNeedCatalogRetry>(_load);
    on<MultiNeedChoiceToggled>(_toggle);
    on<MultiNeedLineRemoved>(_remove);
    on<MultiNeedLineReplaced>(_replace);
    on<MultiNeedQuantityChanged>(_quantity);
    on<MultiNeedDescriptionChanged>(_description);
    on<MultiNeedStepAdvanced>(_advance);
    on<MultiNeedStepBack>(_back);
    on<MultiNeedAuthorityChanged>(
      (e, emit) => _edit(emit, (s) => s.copyWith(authority: e.value)),
    );
    on<MultiNeedSharingChanged>(
      (e, emit) => _edit(emit, (s) => s.copyWith(sharing: e.value)),
    );
    on<MultiNeedSubmitRequested>(_submit);
    on<MultiNeedRestoreDraft>((e, emit) => emit(e.draft));
    add(const MultiNeedCatalogRequested());
  }
  final MultiNeedRepository _repository;
  bool _busy = false;

  Future<void> _load(MultiNeedEvent event, Emitter<MultiNeedState> emit) async {
    final previous = state is MultiNeedEditing
        ? state as MultiNeedEditing
        : null;
    if (previous == null) emit(const MultiNeedLoading());
    try {
      final catalog = await _repository.loadCatalog();
      emit(
        previous == null
            ? MultiNeedEditing(
                catalog: catalog,
                lines: const [],
                step: MultiNeedStep.catalog,
                description: '',
                authority: false,
                sharing: false,
              )
            : previous.copyWith(
                catalog: catalog,
                catalogOutdated: previous.lines.any(
                  (line) => !catalog.any(
                    (choice) =>
                        choice.standardVersionId ==
                        line.choice.standardVersionId,
                  ),
                ),
                clearFailure: true,
              ),
      );
    } on MultiNeedFailure catch (e) {
      emit(
        previous == null
            ? MultiNeedLoadFailed(e.type)
            : previous.copyWith(failure: e.type),
      );
    } catch (_) {
      emit(
        previous == null
            ? const MultiNeedLoadFailed(MultiNeedFailureType.unexpected)
            : previous.copyWith(failure: MultiNeedFailureType.unexpected),
      );
    }
  }

  void _toggle(
    MultiNeedChoiceToggled e,
    Emitter<MultiNeedState> emit,
  ) => _edit(emit, (s) {
    final exists = s.lines.any(
      (line) => line.choice.standardVersionId == e.choice.standardVersionId,
    );
    final lines = exists
        ? s.lines
              .where(
                (line) =>
                    line.choice.standardVersionId != e.choice.standardVersionId,
              )
              .toList()
        : [...s.lines, NeedDraft(choice: e.choice, quantity: '1')];
    return s.copyWith(
      lines: lines,
      clearFailure: true,
      catalogOutdated: lines.any(
        (line) => !s.catalog.any(
          (choice) => choice.standardVersionId == line.choice.standardVersionId,
        ),
      ),
    );
  });
  void _remove(MultiNeedLineRemoved e, Emitter<MultiNeedState> emit) =>
      _edit(emit, (s) {
        final lines = s.lines
            .where((x) => x.choice.standardVersionId != e.id)
            .toList();
        return s.copyWith(
          lines: lines,
          catalogOutdated: lines.any(
            (line) => !s.catalog.any(
              (choice) =>
                  choice.standardVersionId == line.choice.standardVersionId,
            ),
          ),
        );
      });
  void _replace(MultiNeedLineReplaced e, Emitter<MultiNeedState> emit) => _edit(
    emit,
    (s) => s.copyWith(
      lines: s.lines
          .map(
            (x) => x.choice.standardVersionId == e.oldId
                ? x.copyWith(choice: e.choice)
                : x,
          )
          .toList(),
      catalogOutdated: s.lines.any(
        (x) =>
            x.choice.standardVersionId != e.oldId &&
            !s.catalog.any(
              (c) => c.standardVersionId == x.choice.standardVersionId,
            ),
      ),
    ),
  );
  void _quantity(MultiNeedQuantityChanged e, Emitter<MultiNeedState> emit) =>
      _edit(
        emit,
        (s) => s.copyWith(
          lines: s.lines
              .map(
                (x) => x.choice.standardVersionId == e.id
                    ? x.copyWith(quantity: e.quantity)
                    : x,
              )
              .toList(),
        ),
      );
  void _description(
    MultiNeedDescriptionChanged e,
    Emitter<MultiNeedState> emit,
  ) => _edit(emit, (s) => s.copyWith(description: e.description));
  void _advance(MultiNeedStepAdvanced e, Emitter<MultiNeedState> emit) => _edit(
    emit,
    (s) => s.copyWith(
      step: switch (s.step) {
        MultiNeedStep.catalog => MultiNeedStep.quantities,
        MultiNeedStep.quantities => MultiNeedStep.review,
        MultiNeedStep.review => MultiNeedStep.confirmation,
        MultiNeedStep.confirmation => s.step,
      },
      clearFailure: true,
    ),
  );
  void _back(MultiNeedStepBack e, Emitter<MultiNeedState> emit) => _edit(
    emit,
    (s) => s.copyWith(
      step: switch (s.step) {
        MultiNeedStep.catalog => s.step,
        MultiNeedStep.quantities => MultiNeedStep.catalog,
        MultiNeedStep.review => MultiNeedStep.quantities,
        MultiNeedStep.confirmation => MultiNeedStep.review,
      },
    ),
  );
  void _edit(
    Emitter<MultiNeedState> emit,
    MultiNeedEditing Function(MultiNeedEditing) change,
  ) {
    if (state case final MultiNeedEditing current) emit(change(current));
  }

  Future<void> _submit(
    MultiNeedSubmitRequested event,
    Emitter<MultiNeedState> emit,
  ) async {
    if (_busy || state is! MultiNeedEditing) return;
    final current = state as MultiNeedEditing;
    if (current.catalogOutdated) {
      emit(current.copyWith(failure: MultiNeedFailureType.staleCatalog));
      return;
    }
    final submission = MultiNeedSubmission(
      description: current.description,
      needs: current.lines,
      authorityConfirmed: current.authority,
      sharingAgreed: current.sharing,
    );
    _busy = true;
    emit(const MultiNeedSubmitting());
    try {
      emit(
        MultiNeedSucceeded(
          await _repository.submit(submission, profileHint: event.profileHint),
        ),
      );
    } on MultiNeedFailure catch (e) {
      emit(
        e.type == MultiNeedFailureType.staleCatalog
            ? current.copyWith(failure: e.type, catalogOutdated: true)
            : MultiNeedSubmitFailed(e.type, current),
      );
    } catch (_) {
      emit(MultiNeedSubmitFailed(MultiNeedFailureType.unexpected, current));
    } finally {
      _busy = false;
    }
  }
}
