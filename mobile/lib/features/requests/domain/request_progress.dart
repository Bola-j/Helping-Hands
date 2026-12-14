class RequestProgress {
  const RequestProgress({
    required this.id,
    required this.reference,
    required this.status,
    required this.description,
    required this.needs,
    required this.history,
    required this.isMultiNeed,
    required this.version,
    this.clarificationNotes = const {},
  });

  final String id;
  final String reference;
  final String? status;
  final String? description;
  final List<NeedProgress> needs;
  final List<ProgressHistoryEvent> history;
  final bool isMultiNeed;
  final String version;
  final Map<String, String> clarificationNotes;

  RequestProgress withClarificationNotes(Map<String, String> notes) =>
      RequestProgress(
        id: id,
        reference: reference,
        status: status,
        description: description,
        needs: needs,
        history: history
            .map((event) {
              final reason =
                  event.entityType == 'Need' && event.action == 'Clarification'
                  ? notes[event.entityId]
                  : null;
              return reason == null
                  ? event
                  : ProgressHistoryEvent(
                      entityType: event.entityType,
                      entityId: event.entityId,
                      action: event.action,
                      occurredAt: event.occurredAt,
                      reason: reason,
                    );
            })
            .toList(growable: false),
        isMultiNeed: isMultiNeed,
        version: version,
        clarificationNotes: notes,
      );

  factory RequestProgress.fromApi(
    Map<String, dynamic> json,
    Map<String, dynamic> request,
  ) => RequestProgress(
    id: json['id'] as String,
    reference: json['reference'] as String,
    status: json['status'] as String?,
    description: json['description'] as String?,
    needs: (json['needs'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NeedProgress.fromApi)
        .toList(growable: false),
    history: (json['history'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ProgressHistoryEvent.fromApi)
        .toList(growable: false),
    isMultiNeed: request['isMultiNeed'] as bool? ?? false,
    version: request['version'] as String,
  );

  List<ProgressHistoryEvent> get newestFirst => history.toList()
    ..sort((a, b) {
      final byTime = b.occurredAt.compareTo(a.occurredAt);
      return byTime == 0 ? a.entityId.compareTo(b.entityId) : byTime;
    });
}

class NeedProgress {
  const NeedProgress({
    required this.id,
    required this.service,
    required this.standard,
    required this.requiredQuantity,
    required this.status,
    required this.assignedQuantity,
    required this.acceptedQuantity,
    required this.remainingQuantity,
    required this.assignments,
  });

  final String? id;
  final String? service;
  final String? standard;
  final num? requiredQuantity;
  final String? status;
  final num assignedQuantity;
  final num acceptedQuantity;
  final num? remainingQuantity;
  final List<RequestAssignment> assignments;

  factory NeedProgress.fromApi(Map<String, dynamic> json) => NeedProgress(
    id: json['needId'] as String?,
    service: json['service'] as String?,
    standard: json['standard'] as String?,
    requiredQuantity: json['requiredQuantity'] as num?,
    status: json['status'] as String?,
    assignedQuantity: json['assignedQuantity'] as num? ?? 0,
    acceptedQuantity: json['acceptedQuantity'] as num? ?? 0,
    remainingQuantity: json['remainingQuantity'] as num?,
    assignments: (json['assignments'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RequestAssignment.fromApi)
        .toList(growable: false),
  );
}

class RequestAssignment {
  const RequestAssignment({
    required this.id,
    required this.reference,
    required this.scopeDescription,
    required this.assignedQuantity,
    required this.acceptedQuantity,
    required this.status,
    required this.reports,
  });

  final String id;
  final String reference;
  final String scopeDescription;
  final num assignedQuantity;
  final num acceptedQuantity;
  final String status;
  final List<ParticipantReport> reports;

  factory RequestAssignment.fromApi(Map<String, dynamic> json) =>
      RequestAssignment(
        id: json['id'] as String,
        reference: json['reference'] as String,
        scopeDescription: json['scopeDescription'] as String? ?? '',
        assignedQuantity: json['assignedQuantity'] as num? ?? 0,
        acceptedQuantity: json['acceptedQuantity'] as num? ?? 0,
        status: json['status'] as String? ?? '',
        reports: (json['outcomes'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ParticipantReport.fromApi)
            .toList(growable: false),
      );
}

class ParticipantReport {
  const ParticipantReport({
    required this.id,
    required this.reference,
    required this.reportedQuantity,
    required this.description,
    required this.status,
    required this.submittedAt,
  });

  final String id;
  final String reference;
  final num reportedQuantity;
  final String description;
  final String status;
  final DateTime? submittedAt;

  factory ParticipantReport.fromApi(Map<String, dynamic> json) =>
      ParticipantReport(
        id: json['id'] as String,
        reference: json['reference'] as String,
        reportedQuantity: json['reportedQuantity'] as num? ?? 0,
        description: json['description'] as String? ?? '',
        status: json['status'] as String? ?? '',
        submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
      );
}

class ProgressHistoryEvent {
  const ProgressHistoryEvent({
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.occurredAt,
    this.reason,
  });

  final String entityType;
  final String entityId;
  final String action;
  final DateTime occurredAt;
  final String? reason;

  factory ProgressHistoryEvent.fromApi(Map<String, dynamic> json) =>
      ProgressHistoryEvent(
        entityType: json['entityType'] as String? ?? 'Request',
        entityId: json['entityId'] as String,
        action: json['action'] as String? ?? '',
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        reason: json['reason'] as String?,
      );
}

class NeedClarificationHistory {
  const NeedClarificationHistory({required this.action, this.reason});

  final String action;
  final String? reason;

  factory NeedClarificationHistory.fromApi(Map<String, dynamic> json) =>
      NeedClarificationHistory(
        action: json['action'] as String? ?? '',
        reason: json['reason'] as String?,
      );
}
