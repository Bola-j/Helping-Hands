import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';
import 'package:mobile/features/third_party_requester/application/requester_intake_bloc.dart';
import 'package:mobile/features/third_party_requester/domain/requester_failure.dart';
import 'package:mobile/features/third_party_requester/domain/requester_models.dart';
import 'package:mobile/features/third_party_requester/domain/requester_repository.dart';

void main() {
  late FakeRequesterRepository repository;
  late RequesterIntakeBloc bloc;

  setUp(() {
    repository = FakeRequesterRepository();
    bloc = RequesterIntakeBloc(
      repository,
      idempotencyKeyFactory: () => 'fictional-idempotency-key',
    );
  });

  tearDown(() => bloc.close());

  test('shows confirmed receipt only after successful intake result', () async {
    await bloc.stream.firstWhere((state) => state is RequesterIntakeEditing);
    bloc.add(const RequesterDraftChanged(draft));
    await bloc.stream.firstWhere(
      (state) => state is RequesterIntakeEditing && state.draft != null,
    );

    bloc.add(const RequesterIntakeSubmitted());
    final success =
        await bloc.stream.firstWhere(
              (state) => state is RequesterIntakeSucceeded,
            )
            as RequesterIntakeSucceeded;

    expect(success.receipt.reference, 'REQ-FICTIONAL-18');
    expect(repository.keys, ['fictional-idempotency-key']);
  });

  test(
    'retains draft and requires explicit retry after uncertain write',
    () async {
      repository.failures.add(
        const RequesterFailure(RequesterFailureType.outcomeUnconfirmed),
      );
      await bloc.stream.firstWhere((state) => state is RequesterIntakeEditing);
      bloc.add(const RequesterDraftChanged(draft));
      await bloc.stream.firstWhere(
        (state) => state is RequesterIntakeEditing && state.draft != null,
      );
      bloc.add(const RequesterIntakeSubmitted());
      final failed =
          await bloc.stream.firstWhere(
                (state) => state is RequesterIntakeFailed,
              )
              as RequesterIntakeFailed;

      expect(failed.failure, RequesterFailureType.outcomeUnconfirmed);
      expect(failed.draft.description, draft.description);
      expect(repository.keys, ['fictional-idempotency-key']);
      expect(bloc.state, isNot(isA<RequesterIntakeSucceeded>()));

      bloc.add(const RequesterIntakeRetryRequested());
      final retried =
          await bloc.stream.firstWhere(
                (state) => state is RequesterIntakeSucceeded,
              )
              as RequesterIntakeSucceeded;
      expect(retried.receipt.id, 'request-id');
      expect(repository.keys, [
        'fictional-idempotency-key',
        'fictional-idempotency-key',
      ]);
    },
  );

  test(
    'marks a saved standard stale when the current catalog changes',
    () async {
      await bloc.stream.firstWhere((state) => state is RequesterIntakeEditing);
      bloc.add(const RequesterDraftChanged(draft));
      await bloc.stream.firstWhere(
        (state) => state is RequesterIntakeEditing && state.draft != null,
      );
      repository.catalog = [choiceB];

      bloc.add(const RequesterCatalogReloaded());
      final state =
          await bloc.stream.firstWhere(
                (value) =>
                    value is RequesterIntakeEditing && value.hasStaleSelection,
              )
              as RequesterIntakeEditing;
      expect(state.draft?.needs.single.standardVersionId, 'standard-a');
    },
  );
}

const choiceA = CatalogChoice(
  categoryCode: 'FOOD',
  serviceName: 'Fictional food support',
  standardName: 'Fictional household kit',
  standardVersionId: 'standard-a',
  components: [],
);

const choiceB = CatalogChoice(
  categoryCode: 'HEALTH',
  serviceName: 'Fictional health support',
  standardName: 'Fictional care kit',
  standardVersionId: 'standard-b',
  components: [],
);

const draft = RequesterIntakeSubmission(
  displayName: 'Fictional case',
  isFamily: false,
  description: 'Fictional need details',
  authorityConfirmed: true,
  sharingAgreed: true,
  needs: [RequesterNeedSelection(standardVersionId: 'standard-a', quantity: 1)],
);

class FakeRequesterRepository implements ThirdPartyRequesterRepository {
  List<CatalogChoice> catalog = [choiceA];
  final keys = <String>[];
  final failures = <RequesterFailure>[];

  @override
  Future<List<CatalogChoice>> loadCatalog() async => catalog;

  @override
  Future<RequesterReceipt> submit(
    RequesterIntakeSubmission submission, {
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    if (failures.isNotEmpty) throw failures.removeAt(0);
    return const RequesterReceipt(
      id: 'request-id',
      reference: 'REQ-FICTIONAL-18',
    );
  }

  @override
  Future<RequesterPage> loadOwnRequests({String? cursor, int limit = 25}) =>
      throw UnimplementedError();

  @override
  Future<RequesterProgress> loadProgress(String requestId) =>
      throw UnimplementedError();

  @override
  Future<RequesterAttachment> uploadPriorHelpEvidence({
    required String requestId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
  }) => throw UnimplementedError();

  @override
  Future<RequesterAttachmentDownload> downloadPriorHelpEvidence(
    String requestId,
    String attachmentId,
  ) => throw UnimplementedError();

  @override
  Future<RequesterAttachmentDownload> downloadClearedOutcomeEvidence(
    String requestId,
    String attachmentId,
  ) => throw UnimplementedError();

  @override
  Future<void> submitFeedback({
    required String requestId,
    required String outcomeId,
    required String choice,
    required String? reason,
    required String version,
  }) => throw UnimplementedError();
}
