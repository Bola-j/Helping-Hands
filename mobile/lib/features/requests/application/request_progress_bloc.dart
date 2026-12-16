import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/request_progress.dart';
import '../domain/request_progress_failure.dart';
import '../domain/request_progress_repository.dart';

sealed class RequestProgressEvent {
  const RequestProgressEvent();
}

final class RequestProgressRequested extends RequestProgressEvent {
  const RequestProgressRequested(this.requestId);
  final String requestId;
}

final class RequestProgressRefreshed extends RequestProgressEvent {
  const RequestProgressRefreshed();
}

final class ClarificationResponseRequested extends RequestProgressEvent {
  const ClarificationResponseRequested({
    required this.needId,
    required this.response,
  });
  final String? needId;
  final String response;
}

sealed class RequestProgressState {
  const RequestProgressState();
}

final class RequestProgressLoading extends RequestProgressState {
  const RequestProgressLoading();
}

final class RequestProgressLoaded extends RequestProgressState {
  const RequestProgressLoaded(
    this.progress, {
    this.refreshing = false,
    this.refreshFailure,
    this.actionFailure,
    this.responseSubmitted = false,
  });

  final RequestProgress progress;
  final bool refreshing;
  final RequestProgressFailureType? refreshFailure;
  final RequestProgressFailureType? actionFailure;
  final bool responseSubmitted;
}

final class RequestProgressSubmitting extends RequestProgressState {
  const RequestProgressSubmitting(this.progress);
  final RequestProgress progress;
}

final class RequestProgressFailed extends RequestProgressState {
  const RequestProgressFailed(this.failure);
  final RequestProgressFailureType failure;
}

class RequestProgressBloc
    extends Bloc<RequestProgressEvent, RequestProgressState> {
  RequestProgressBloc(this._repository)
    : super(const RequestProgressLoading()) {
    on<RequestProgressRequested>(_load);
    on<RequestProgressRefreshed>(_refresh);
    on<ClarificationResponseRequested>(_respond);
  }

  final RequestProgressRepository _repository;
  String? _requestId;

  Future<void> _load(
    RequestProgressRequested event,
    Emitter<RequestProgressState> emit,
  ) async {
    _requestId = event.requestId;
    emit(const RequestProgressLoading());
    await _loadProgress(event.requestId, emit);
  }

  Future<void> _refresh(
    RequestProgressRefreshed event,
    Emitter<RequestProgressState> emit,
  ) async {
    final current = state;
    final id = _requestId;
    if (id == null) return;
    if (current case RequestProgressLoaded(:final progress)) {
      emit(RequestProgressLoaded(progress, refreshing: true));
      await _loadProgress(id, emit, previous: progress);
      return;
    }
    emit(const RequestProgressLoading());
    await _loadProgress(id, emit);
  }

  Future<void> _loadProgress(
    String id,
    Emitter<RequestProgressState> emit, {
    RequestProgress? previous,
  }) async {
    try {
      emit(RequestProgressLoaded(await _repository.load(id)));
    } on RequestProgressFailure catch (failure) {
      if (previous != null &&
          (failure.type == RequestProgressFailureType.unavailable ||
              failure.type == RequestProgressFailureType.unexpected)) {
        emit(RequestProgressLoaded(previous, refreshFailure: failure.type));
      } else {
        emit(RequestProgressFailed(failure.type));
      }
    } catch (_) {
      if (previous != null) {
        emit(
          RequestProgressLoaded(
            previous,
            refreshFailure: RequestProgressFailureType.unexpected,
          ),
        );
      } else {
        emit(
          const RequestProgressFailed(RequestProgressFailureType.unexpected),
        );
      }
    }
  }

  Future<void> _respond(
    ClarificationResponseRequested event,
    Emitter<RequestProgressState> emit,
  ) async {
    final current = state;
    if (current is! RequestProgressLoaded || event.response.trim().isEmpty) {
      return;
    }
    emit(RequestProgressSubmitting(current.progress));
    try {
      await _repository.respondToClarification(
        progress: current.progress,
        needId: event.needId,
        response: event.response,
      );
      emit(RequestProgressLoaded(current.progress, responseSubmitted: true));
    } on RequestProgressFailure catch (failure) {
      if (_requiresProtectedDataClear(failure.type)) {
        emit(RequestProgressFailed(failure.type));
      } else {
        emit(
          RequestProgressLoaded(current.progress, actionFailure: failure.type),
        );
      }
    } catch (_) {
      emit(
        RequestProgressLoaded(
          current.progress,
          actionFailure: RequestProgressFailureType.unexpected,
        ),
      );
    }
  }

  bool _requiresProtectedDataClear(RequestProgressFailureType type) =>
      type == RequestProgressFailureType.sessionExpired ||
      type == RequestProgressFailureType.denied ||
      type == RequestProgressFailureType.notAvailable;
}
