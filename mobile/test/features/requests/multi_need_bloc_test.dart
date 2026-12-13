import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/requests/application/multi_need_bloc.dart';
import 'package:mobile/features/requests/domain/beneficiary_request.dart';
import 'package:mobile/features/requests/domain/multi_need_request.dart';

void main() {
  late FakeMultiNeedRepository repository;
  late MultiNeedBloc bloc;
  setUp(() {
    repository = FakeMultiNeedRepository();
    bloc = MultiNeedBloc(repository);
  });
  tearDown(() => bloc.close());

  test(
    'loads current standards and supports adding, editing and removing lines',
    () async {
      var state =
          await bloc.stream.firstWhere((value) => value is MultiNeedEditing)
              as MultiNeedEditing;
      expect(state.catalog, hasLength(2));
      bloc.add(MultiNeedChoiceToggled(choiceA));
      state =
          await bloc.stream.firstWhere(
                (value) => value is MultiNeedEditing && value.lines.length == 1,
              )
              as MultiNeedEditing;
      bloc.add(const MultiNeedQuantityChanged('version-a', '2.5'));
      state =
          await bloc.stream.firstWhere(
                (value) =>
                    value is MultiNeedEditing &&
                    value.lines.single.quantity == '2.5',
              )
              as MultiNeedEditing;
      bloc.add(MultiNeedChoiceToggled(choiceB));
      state =
          await bloc.stream.firstWhere(
                (value) => value is MultiNeedEditing && value.lines.length == 2,
              )
              as MultiNeedEditing;
      expect(state.lines.map((line) => line.choice.standardVersionId), [
        'version-a',
        'version-b',
      ]);
      bloc.add(const MultiNeedLineRemoved('version-a'));
      state =
          await bloc.stream.firstWhere(
                (value) => value is MultiNeedEditing && value.lines.length == 1,
              )
              as MultiNeedEditing;
      expect(state.lines.single.choice.standardVersionId, 'version-b');
    },
  );

  test('replaces a stale catalog item while retaining its quantity', () async {
    await bloc.stream.firstWhere((value) => value is MultiNeedEditing);
    bloc.add(MultiNeedChoiceToggled(choiceA));
    await bloc.stream.firstWhere(
      (value) => value is MultiNeedEditing && value.lines.isNotEmpty,
    );
    repository.catalog = [choiceA2, choiceB];
    repository.failure = const MultiNeedFailure(
      MultiNeedFailureType.staleCatalog,
    );
    bloc.add(const MultiNeedSubmitRequested(null));
    final stale =
        await bloc.stream.firstWhere(
              (value) => value is MultiNeedEditing && value.catalogOutdated,
            )
            as MultiNeedEditing;
    expect(stale.lines.single.quantity, '1');
    bloc.add(const MultiNeedCatalogRetry());
    final refreshed =
        await bloc.stream.firstWhere(
              (value) =>
                  value is MultiNeedEditing &&
                  value.catalog.first.standardVersionId == 'version-a2',
            )
            as MultiNeedEditing;
    expect(refreshed.catalogOutdated, isTrue);
    bloc.add(const MultiNeedLineReplaced('version-a', choiceA2));
    final replaced =
        await bloc.stream.firstWhere(
              (value) =>
                  value is MultiNeedEditing &&
                  value.lines.single.choice.standardVersionId == 'version-a2',
            )
            as MultiNeedEditing;
    expect(replaced.lines.single.quantity, '1');
  });

  test('shows confirmed response only after repository success', () async {
    await bloc.stream.firstWhere((value) => value is MultiNeedEditing);
    addValidDraft(bloc);
    await bloc.stream.firstWhere(
      (value) => value is MultiNeedEditing && value.lines.isNotEmpty,
    );
    bloc.add(const MultiNeedSubmitRequested(null));
    final success =
        await bloc.stream.firstWhere((value) => value is MultiNeedSucceeded)
            as MultiNeedSucceeded;
    expect(success.request.reference, 'REQ-FICTIONAL-42');
  });

  test('keeps draft and does not show success for uncertain result', () async {
    repository.failure = const MultiNeedFailure(
      MultiNeedFailureType.outcomeUnconfirmed,
    );
    await bloc.stream.firstWhere((value) => value is MultiNeedEditing);
    addValidDraft(bloc);
    await bloc.stream.firstWhere(
      (value) => value is MultiNeedEditing && value.lines.isNotEmpty,
    );
    bloc.add(const MultiNeedSubmitRequested(null));
    final failed =
        await bloc.stream.firstWhere((value) => value is MultiNeedSubmitFailed)
            as MultiNeedSubmitFailed;
    expect(failed.failure, MultiNeedFailureType.outcomeUnconfirmed);
    expect(failed.draft.lines, hasLength(1));
    expect(bloc.state, isNot(isA<MultiNeedSucceeded>()));
  });
}

void addValidDraft(MultiNeedBloc bloc) {
  bloc.add(MultiNeedChoiceToggled(choiceA));
  bloc.add(const MultiNeedDescriptionChanged('Fictional household request'));
  bloc.add(const MultiNeedAuthorityChanged(true));
  bloc.add(const MultiNeedSharingChanged(true));
}

const choiceA = CatalogChoice(
  categoryCode: 'FOOD',
  serviceName: 'Fictional food',
  standardName: 'Fictional household box',
  standardVersionId: 'version-a',
  components: [CatalogComponent(name: 'Rice', quantity: 2, unit: 'kg')],
);
const choiceA2 = CatalogChoice(
  categoryCode: 'FOOD',
  serviceName: 'Fictional food',
  standardName: 'Fictional household box',
  standardVersionId: 'version-a2',
  components: [CatalogComponent(name: 'Rice', quantity: 2, unit: 'kg')],
);
const choiceB = CatalogChoice(
  categoryCode: 'HEALTH',
  serviceName: 'Fictional health',
  standardName: 'Fictional care pack',
  standardVersionId: 'version-b',
  components: [CatalogComponent(name: 'Soap', quantity: 3, unit: 'bars')],
);

class FakeMultiNeedRepository implements MultiNeedRepository {
  List<CatalogChoice> catalog = [choiceA, choiceB];
  MultiNeedFailure? failure;
  @override
  Future<List<CatalogChoice>> loadCatalog() async => catalog;
  @override
  Future<BeneficiaryRequest> submit(
    MultiNeedSubmission submission, {
    profileHint,
  }) async {
    if (failure case final value?) throw value;
    return const BeneficiaryRequest(
      id: 'fictional-request',
      reference: 'REQ-FICTIONAL-42',
      isMultiNeed: true,
      description: 'Fictional household request',
      status: 'Submitted',
      createdAt: null,
    );
  }
}
