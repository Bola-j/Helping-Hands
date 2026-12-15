import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/requester_failure.dart';
import '../domain/requester_models.dart';
import '../domain/requester_repository.dart';

sealed class RequesterWorkspaceEvent {
  const RequesterWorkspaceEvent();
}

final class RequesterRequestsOpened extends RequesterWorkspaceEvent {
  const RequesterRequestsOpened();
}

final class RequesterProgressOpened extends RequesterWorkspaceEvent {
  const RequesterProgressOpened(this.requestId);
  final String requestId;
}

final class RequesterWorkspaceRefreshed extends RequesterWorkspaceEvent {
  const RequesterWorkspaceRefreshed();
}

final class RequesterFeedbackSent extends RequesterWorkspaceEvent {
  const RequesterFeedbackSent({
    required this.requestId,
    required this.outcomeId,
    required this.choice,
    required this.reason,
    required this.version,
  });
  final String requestId, outcomeId, choice, version;
  final String? reason;
}

sealed class RequesterWorkspaceState {
  const RequesterWorkspaceState();
}

final class RequesterWorkspaceLoading extends RequesterWorkspaceState {
  const RequesterWorkspaceLoading();
}

final class RequesterRequestsLoaded extends RequesterWorkspaceState {
  const RequesterRequestsLoaded(this.page, {this.feedbackSent = false});
  final RequesterPage page;
  final bool feedbackSent;
}

final class RequesterProgressLoaded extends RequesterWorkspaceState {
  const RequesterProgressLoaded(
    this.progress, {
    this.feedbackSending = false,
    this.feedbackSent = false,
  });
  final RequesterProgress progress;
  final bool feedbackSending, feedbackSent;
}

final class RequesterWorkspaceFailed extends RequesterWorkspaceState {
  const RequesterWorkspaceFailed(this.failure);
  final RequesterFailureType failure;
}

class RequesterWorkspaceBloc
    extends Bloc<RequesterWorkspaceEvent, RequesterWorkspaceState> {
  RequesterWorkspaceBloc(this._repository)
    : super(const RequesterWorkspaceLoading()) {
    on<RequesterRequestsOpened>(_loadRequests);
    on<RequesterProgressOpened>(_loadProgress);
    on<RequesterWorkspaceRefreshed>(_refresh);
    on<RequesterFeedbackSent>(_sendFeedback);
  }
  final ThirdPartyRequesterRepository _repository;

  Future<void> _loadRequests(
    RequesterRequestsOpened event,
    Emitter<RequesterWorkspaceState> emit,
  ) async {
    emit(const RequesterWorkspaceLoading());
    try {
      emit(RequesterRequestsLoaded(await _repository.loadOwnRequests()));
    } on RequesterFailure catch (failure) {
      emit(RequesterWorkspaceFailed(failure.type));
    } catch (_) {
      emit(const RequesterWorkspaceFailed(RequesterFailureType.unexpected));
    }
  }

  Future<void> _loadProgress(
    RequesterProgressOpened event,
    Emitter<RequesterWorkspaceState> emit,
  ) async {
    emit(const RequesterWorkspaceLoading());
    try {
      emit(
        RequesterProgressLoaded(
          await _repository.loadProgress(event.requestId),
        ),
      );
    } on RequesterFailure catch (failure) {
      emit(RequesterWorkspaceFailed(failure.type));
    } catch (_) {
      emit(const RequesterWorkspaceFailed(RequesterFailureType.unexpected));
    }
  }

  Future<void> _refresh(
    RequesterWorkspaceRefreshed event,
    Emitter<RequesterWorkspaceState> emit,
  ) async {
    final current = state;
    if (current is RequesterRequestsLoaded) {
      return _loadRequests(const RequesterRequestsOpened(), emit);
    }
  }

  Future<void> _sendFeedback(
    RequesterFeedbackSent event,
    Emitter<RequesterWorkspaceState> emit,
  ) async {
    final current = state;
    if (current is! RequesterProgressLoaded) return;
    emit(RequesterProgressLoaded(current.progress, feedbackSending: true));
    try {
      await _repository.submitFeedback(
        requestId: event.requestId,
        outcomeId: event.outcomeId,
        choice: event.choice,
        reason: event.reason,
        version: event.version,
      );
      emit(
        RequesterProgressLoaded(
          await _repository.loadProgress(event.requestId),
          feedbackSent: true,
        ),
      );
    } on RequesterFailure catch (failure) {
      emit(RequesterWorkspaceFailed(failure.type));
    } catch (_) {
      emit(const RequesterWorkspaceFailed(RequesterFailureType.unexpected));
    }
  }
}
