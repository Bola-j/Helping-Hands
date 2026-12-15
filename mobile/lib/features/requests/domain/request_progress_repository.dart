import 'request_progress.dart';

abstract interface class RequestProgressRepository {
  Future<RequestProgress> load(String requestId);

  Future<void> respondToClarification({
    required RequestProgress progress,
    required String? needId,
    required String response,
  });
}
