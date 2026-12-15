import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../requests/domain/multi_need_request.dart';
import '../domain/requester_failure.dart';
import '../domain/requester_models.dart';
import '../domain/requester_repository.dart';

sealed class RequesterIntakeEvent {
  const RequesterIntakeEvent();
}

final class RequesterCatalogReloaded extends RequesterIntakeEvent {
  const RequesterCatalogReloaded();
}

final class RequesterDraftChanged extends RequesterIntakeEvent {
  const RequesterDraftChanged(this.submission);

  final RequesterIntakeSubmission submission;
}

final class RequesterIntakeSubmitted extends RequesterIntakeEvent {
  const RequesterIntakeSubmitted([this.submission]);

  final RequesterIntakeSubmission? submission;
}

final class RequesterIntakeRetryRequested extends RequesterIntakeEvent {
  const RequesterIntakeRetryRequested();
}

final class RequesterPriorHelpEvidenceUploaded extends RequesterIntakeEvent {
  const RequesterPriorHelpEvidenceUploaded({
    required this.fileName,
    required this.mediaType,
    required this.bytes,
  });
  final String fileName;
  final String mediaType;
  final List<int> bytes;
}

sealed class RequesterIntakeState {
  const RequesterIntakeState();
}

final class RequesterCatalogLoading extends RequesterIntakeState {
  const RequesterCatalogLoading();
}

final class RequesterCatalogFailed extends RequesterIntakeState {
  const RequesterCatalogFailed(this.failure);

  final RequesterFailureType failure;
}

final class RequesterIntakeEditing extends RequesterIntakeState {
  const RequesterIntakeEditing({
    required this.catalog,
    this.draft,
    this.failure,
    this.hasStaleSelection = false,
  });

  final List<CatalogChoice> catalog;
  final RequesterIntakeSubmission? draft;
  final RequesterFailureType? failure;
  final bool hasStaleSelection;
}

final class RequesterIntakeSubmitting extends RequesterIntakeState {
  const RequesterIntakeSubmitting(
    this.draft,
    this.idempotencyKey,
    this.catalog,
  );

  final RequesterIntakeSubmission draft;
  final String idempotencyKey;
  final List<CatalogChoice> catalog;
}

final class RequesterIntakeSucceeded extends RequesterIntakeState {
  const RequesterIntakeSucceeded(
    this.receipt, {
    this.evidenceUploading = false,
    this.evidenceName,
    this.evidenceFailure,
  });

  final RequesterReceipt receipt;
  final bool evidenceUploading;
  final String? evidenceName;
  final RequesterFailureType? evidenceFailure;
}

final class RequesterIntakeFailed extends RequesterIntakeState {
  const RequesterIntakeFailed({
    required this.failure,
    required this.catalog,
    required this.draft,
    required this.idempotencyKey,
  });

  final RequesterFailureType failure;
  final List<CatalogChoice> catalog;
  final RequesterIntakeSubmission draft;
  final String idempotencyKey;
}

class RequesterIntakeBloc
    extends Bloc<RequesterIntakeEvent, RequesterIntakeState> {
  RequesterIntakeBloc(
    this._repository, {
    String Function()? idempotencyKeyFactory,
  }) : _idempotencyKeyFactory = idempotencyKeyFactory ?? _newIdempotencyKey,
       super(const RequesterCatalogLoading()) {
    on<RequesterCatalogReloaded>(_loadCatalog);
    on<RequesterDraftChanged>(_changeDraft);
    on<RequesterIntakeSubmitted>(_submit);
    on<RequesterIntakeRetryRequested>(_retry);
    on<RequesterPriorHelpEvidenceUploaded>(_uploadEvidence);
    add(const RequesterCatalogReloaded());
  }

  final ThirdPartyRequesterRepository _repository;
  final String Function() _idempotencyKeyFactory;

  Future<void> _loadCatalog(
    RequesterCatalogReloaded event,
    Emitter<RequesterIntakeState> emit,
  ) async {
    final previous = state is RequesterIntakeEditing
        ? state as RequesterIntakeEditing
        : null;
    if (previous == null) emit(const RequesterCatalogLoading());
    try {
      final catalog = await _repository.loadCatalog();
      emit(
        RequesterIntakeEditing(
          catalog: catalog,
          draft: previous?.draft,
          hasStaleSelection:
              previous?.draft?.needs.any(
                (need) => !catalog.any(
                  (choice) =>
                      choice.standardVersionId == need.standardVersionId,
                ),
              ) ??
              false,
        ),
      );
    } on RequesterFailure catch (failure) {
      if (previous == null) {
        emit(RequesterCatalogFailed(failure.type));
        return;
      }
      emit(
        RequesterIntakeEditing(
          catalog: previous.catalog,
          draft: previous.draft,
          failure: failure.type,
          hasStaleSelection: previous.hasStaleSelection,
        ),
      );
    } catch (_) {
      if (previous == null) {
        emit(const RequesterCatalogFailed(RequesterFailureType.unexpected));
        return;
      }
      emit(
        RequesterIntakeEditing(
          catalog: previous.catalog,
          draft: previous.draft,
          failure: RequesterFailureType.unexpected,
          hasStaleSelection: previous.hasStaleSelection,
        ),
      );
    }
  }

  void _changeDraft(
    RequesterDraftChanged event,
    Emitter<RequesterIntakeState> emit,
  ) {
    final current = state;
    if (current is RequesterIntakeEditing) {
      emit(
        RequesterIntakeEditing(
          catalog: current.catalog,
          draft: event.submission,
        ),
      );
    } else if (current is RequesterIntakeFailed &&
        current.failure != RequesterFailureType.outcomeUnconfirmed) {
      emit(
        RequesterIntakeEditing(
          catalog: current.catalog,
          draft: event.submission,
        ),
      );
    }
  }

  Future<void> _submit(
    RequesterIntakeSubmitted event,
    Emitter<RequesterIntakeState> emit,
  ) async {
    final current = state;
    final catalog = switch (current) {
      RequesterIntakeEditing(:final catalog) => catalog,
      RequesterIntakeFailed(:final catalog) => catalog,
      _ => null,
    };
    final submission =
        event.submission ??
        switch (current) {
          RequesterIntakeEditing(:final draft) => draft,
          RequesterIntakeFailed(:final draft) => draft,
          _ => null,
        };
    if (catalog == null || submission == null) return;
    await _send(catalog, submission, _idempotencyKeyFactory(), emit);
  }

  Future<void> _retry(
    RequesterIntakeRetryRequested event,
    Emitter<RequesterIntakeState> emit,
  ) async {
    final current = state;
    if (current is! RequesterIntakeFailed ||
        current.failure != RequesterFailureType.outcomeUnconfirmed) {
      return;
    }
    await _send(current.catalog, current.draft, current.idempotencyKey, emit);
  }

  Future<void> _uploadEvidence(
    RequesterPriorHelpEvidenceUploaded event,
    Emitter<RequesterIntakeState> emit,
  ) async {
    final current = state;
    if (current is! RequesterIntakeSucceeded ||
        current.evidenceName != null ||
        current.evidenceUploading ||
        current.evidenceFailure == RequesterFailureType.outcomeUnconfirmed) {
      return;
    }
    emit(RequesterIntakeSucceeded(current.receipt, evidenceUploading: true));
    try {
      final attachment = await _repository.uploadPriorHelpEvidence(
        requestId: current.receipt.id,
        fileName: event.fileName,
        mediaType: event.mediaType,
        bytes: event.bytes,
      );
      emit(
        RequesterIntakeSucceeded(
          current.receipt,
          evidenceName: attachment.originalName,
        ),
      );
    } on RequesterFailure catch (failure) {
      emit(
        RequesterIntakeSucceeded(
          current.receipt,
          evidenceFailure: failure.type,
        ),
      );
    } catch (_) {
      emit(
        RequesterIntakeSucceeded(
          current.receipt,
          evidenceFailure: RequesterFailureType.outcomeUnconfirmed,
        ),
      );
    }
  }

  Future<void> _send(
    List<CatalogChoice> catalog,
    RequesterIntakeSubmission draft,
    String key,
    Emitter<RequesterIntakeState> emit,
  ) async {
    emit(RequesterIntakeSubmitting(draft, key, catalog));
    try {
      final receipt = await _repository.submit(draft, idempotencyKey: key);
      emit(RequesterIntakeSucceeded(receipt));
    } on RequesterFailure catch (failure) {
      emit(
        RequesterIntakeFailed(
          failure: failure.type,
          catalog: catalog,
          draft: draft,
          idempotencyKey: key,
        ),
      );
    } catch (_) {
      emit(
        RequesterIntakeFailed(
          failure: RequesterFailureType.unexpected,
          catalog: catalog,
          draft: draft,
          idempotencyKey: key,
        ),
      );
    }
  }

  static String _newIdempotencyKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
