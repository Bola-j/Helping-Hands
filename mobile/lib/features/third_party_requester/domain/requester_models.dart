class RequesterNeedSelection {
  const RequesterNeedSelection({
    required this.standardVersionId,
    required this.quantity,
  });

  final String standardVersionId;
  final num quantity;

  Map<String, Object?> toJson() => {
    'standardVersionId': standardVersionId,
    'quantity': quantity,
  };
}

class RequesterIntakeSubmission {
  const RequesterIntakeSubmission({
    required this.displayName,
    required this.isFamily,
    required this.description,
    required this.authorityConfirmed,
    required this.sharingAgreed,
    required this.needs,
    this.contactDetails,
    this.priorHelpDescription,
    this.priorHelpQuantity,
    this.priorHelpDate,
  });

  final String displayName;
  final String? contactDetails;
  final bool isFamily;
  final String description;
  final bool authorityConfirmed;
  final bool sharingAgreed;
  final List<RequesterNeedSelection> needs;
  final String? priorHelpDescription;
  final num? priorHelpQuantity;
  final DateTime? priorHelpDate;

  Map<String, Object?> toJson() => {
    'displayName': displayName.trim(),
    'contactDetails': _trimmedOrNull(contactDetails),
    'isFamily': isFamily,
    'description': description.trim(),
    'authorityConfirmed': authorityConfirmed,
    'sharingAgreed': sharingAgreed,
    'needs': needs.map((need) => need.toJson()).toList(growable: false),
    'priorHelpDescription': _trimmedOrNull(priorHelpDescription),
    'priorHelpQuantity': priorHelpQuantity,
    'priorHelpDate': priorHelpDate?.toIso8601String().split('T').first,
  };

  static String? _trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class RequesterReceipt {
  const RequesterReceipt({required this.id, required this.reference});

  final String id;
  final String reference;

  factory RequesterReceipt.fromJson(Map<String, dynamic> json) =>
      RequesterReceipt(
        id: json['id'] as String,
        reference: json['reference'] as String,
      );
}

class RequesterRequestSummary {
  const RequesterRequestSummary({
    required this.id,
    required this.reference,
    required this.status,
    required this.version,
    this.createdAt,
  });

  final String id;
  final String reference;
  final String status;
  final String version;
  final DateTime? createdAt;

  factory RequesterRequestSummary.fromJson(Map<String, dynamic> json) =>
      RequesterRequestSummary(
        id: json['id'] as String,
        reference: json['reference'] as String,
        status: json['status'] as String,
        version: json['version'] as String,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );
}

class RequesterPage {
  const RequesterPage({required this.items, this.nextCursor});

  final List<RequesterRequestSummary> items;
  final String? nextCursor;
}

class RequesterProgress {
  const RequesterProgress({
    required this.request,
    required this.needs,
    required this.priorHelp,
    required this.priorHelpFiles,
    required this.reports,
    required this.clearedFiles,
    required this.feedback,
    required this.history,
  });

  final RequesterProgressRecord request;
  final List<RequesterNeedRecord> needs;
  final Map<String, dynamic> priorHelp;
  final List<RequesterAttachment> priorHelpFiles;
  final List<RequesterReport> reports;
  final List<RequesterAttachment> clearedFiles;
  final List<RequesterFeedback> feedback;
  final List<RequesterHistoryEvent> history;

  factory RequesterProgress.fromJson(Map<String, dynamic> json) =>
      RequesterProgress(
        request: RequesterProgressRecord.fromJson(
          json['request'] as Map<String, dynamic>,
        ),
        needs: (json['needs'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RequesterNeedRecord.fromJson)
            .toList(growable: false),
        priorHelp: Map<String, dynamic>.from(
          json['priorHelp'] as Map? ?? const {},
        ),
        priorHelpFiles: _items(
          json,
          'priorHelpFiles',
          RequesterAttachment.fromJson,
        ),
        reports: _items(json, 'reports', RequesterReport.fromJson),
        clearedFiles: _items(json, 'files', RequesterAttachment.fromJson),
        feedback: _items(json, 'feedback', RequesterFeedback.fromJson),
        history: _items(json, 'history', RequesterHistoryEvent.fromJson),
      );

  static List<T> _items<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) parse,
  ) => (json[key] as List<dynamic>? ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(parse)
      .toList(growable: false);
}

class RequesterNeedRecord {
  const RequesterNeedRecord({
    required this.id,
    required this.serviceName,
    required this.standardName,
    required this.quantity,
    required this.status,
  });

  final String id;
  final String serviceName;
  final String standardName;
  final num quantity;
  final String status;

  factory RequesterNeedRecord.fromJson(Map<String, dynamic> json) =>
      RequesterNeedRecord(
        id: json['id'] as String,
        serviceName: json['serviceName'] as String,
        standardName: json['standardName'] as String,
        quantity: json['quantity'] as num,
        status: json['status'] as String,
      );
}

class RequesterProgressRecord {
  const RequesterProgressRecord({
    required this.id,
    required this.reference,
    required this.status,
    required this.description,
    required this.version,
  });

  final String id;
  final String reference;
  final String status;
  final String description;
  final String version;

  factory RequesterProgressRecord.fromJson(Map<String, dynamic> json) =>
      RequesterProgressRecord(
        id: json['id'] as String,
        reference: json['reference'] as String,
        status: json['status'] as String,
        description: json['description'] as String,
        version: json['version'] as String,
      );
}

class RequesterAttachment {
  const RequesterAttachment({
    required this.id,
    required this.originalName,
    required this.mediaType,
    required this.sizeBytes,
    this.outcomeId,
  });

  final String id;
  final String originalName;
  final String mediaType;
  final int sizeBytes;
  final String? outcomeId;

  factory RequesterAttachment.fromJson(Map<String, dynamic> json) =>
      RequesterAttachment(
        id: json['id'] as String,
        originalName: json['originalName'] as String,
        mediaType: json['mediaType'] as String,
        sizeBytes: json['sizeBytes'] as int,
        outcomeId: json['outcomeId'] as String?,
      );
}

class RequesterReport {
  const RequesterReport({
    required this.id,
    required this.reference,
    required this.description,
    required this.reportedQuantity,
    required this.status,
    required this.organization,
    required this.hasOpenDispute,
    this.needId,
  });

  final String id;
  final String reference;
  final String description;
  final num reportedQuantity;
  final String status;
  final String organization;
  final bool hasOpenDispute;
  final String? needId;

  factory RequesterReport.fromJson(Map<String, dynamic> json) =>
      RequesterReport(
        id: json['id'] as String,
        reference: json['reference'] as String,
        description: json['description'] as String,
        reportedQuantity: json['reportedQuantity'] as num,
        status: json['status'] as String,
        organization: json['organization'] as String,
        hasOpenDispute: json['hasOpenDispute'] as bool,
        needId: json['needId'] as String?,
      );
}

class RequesterFeedback {
  const RequesterFeedback({
    required this.id,
    required this.outcomeId,
    required this.choice,
    required this.createdAt,
    this.reason,
    this.resolvedAt,
  });

  final String id;
  final String outcomeId;
  final String choice;
  final String? reason;
  final DateTime? createdAt;
  final DateTime? resolvedAt;

  factory RequesterFeedback.fromJson(Map<String, dynamic> json) =>
      RequesterFeedback(
        id: json['id'] as String,
        outcomeId: json['outcomeId'] as String,
        choice: json['choice'] as String,
        reason: json['reason'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
        resolvedAt: DateTime.tryParse(json['resolvedAt'] as String? ?? ''),
      );
}

class RequesterHistoryEvent {
  const RequesterHistoryEvent({required this.action, required this.occurredAt});

  final String action;
  final DateTime? occurredAt;

  factory RequesterHistoryEvent.fromJson(Map<String, dynamic> json) =>
      RequesterHistoryEvent(
        action: json['action'] as String,
        occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? ''),
      );
}

class RequesterAttachmentDownload {
  const RequesterAttachmentDownload({
    required this.bytes,
    required this.mediaType,
    required this.fileName,
  });

  final List<int> bytes;
  final String mediaType;
  final String fileName;
}
