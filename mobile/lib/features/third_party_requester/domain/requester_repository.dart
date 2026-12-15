import '../../requests/domain/multi_need_request.dart';
import 'requester_models.dart';

abstract interface class ThirdPartyRequesterRepository {
  Future<List<CatalogChoice>> loadCatalog();

  Future<RequesterReceipt> submit(
    RequesterIntakeSubmission submission, {
    required String idempotencyKey,
  });

  Future<RequesterPage> loadOwnRequests({String? cursor, int limit = 25});

  Future<RequesterProgress> loadProgress(String requestId);

  Future<RequesterAttachment> uploadPriorHelpEvidence({
    required String requestId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
  });

  Future<RequesterAttachmentDownload> downloadPriorHelpEvidence(
    String requestId,
    String attachmentId,
  );

  Future<RequesterAttachmentDownload> downloadClearedOutcomeEvidence(
    String requestId,
    String attachmentId,
  );

  Future<void> submitFeedback({
    required String requestId,
    required String outcomeId,
    required String choice,
    required String? reason,
    required String version,
  });
}
