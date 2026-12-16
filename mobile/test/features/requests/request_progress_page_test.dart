import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/domain/session_user.dart';
import 'package:mobile/features/requests/application/request_progress_bloc.dart';
import 'package:mobile/features/requests/domain/request_progress.dart';
import 'package:mobile/features/requests/domain/request_progress_failure.dart';
import 'package:mobile/features/requests/domain/request_progress_repository.dart';
import 'package:mobile/features/requests/presentation/request_details_page.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    'details shows API status and participant report without evidence',
    (tester) async {
      await tester.pumpWidget(_detailsApp(_FakeRepository(_progress)));
      await tester.pumpAndSettle();

      final semantics = tester.ensureSemantics();
      final progressSemantics = tester.getSemantics(
        find.byType(LinearProgressIndicator).first,
      );
      expect(
        progressSemantics.label,
        contains('Accepted 50% of requested quantity'),
      );
      expect(progressSemantics.value, '50');
      semantics.dispose();

      expect(find.text('REQ-2026-0042'), findsOneWidget);
      expect(find.text('Under review'), findsNWidgets(2));
      expect(find.text('Participant report'), findsOneWidget);
      expect(find.text('Fictional participant report'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('does not independently prove'),
        findsOneWidget,
      );
      expect(find.textContaining('private.jpg'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'history renders newest update first and empty history honestly',
    (tester) async {
      await tester.pumpWidget(
        _app(RequestHistoryPage(user: _user, progress: _progress)),
      );
      await tester.pumpAndSettle();
      final accepted = find.text('Need accepted after review');
      final submitted = find.text('Request submitted');
      expect(accepted, findsOneWidget);
      expect(submitted, findsOneWidget);
      expect(
        tester.getTopLeft(accepted).dy,
        lessThan(tester.getTopLeft(submitted).dy),
      );

      await tester.pumpWidget(
        _app(
          RequestHistoryPage(
            user: _user,
            progress: _progress.copyWith(history: const []),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('No history updates are available for this request yet.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('denied request detail shows access state, not an empty result', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailsApp(_FakeRepository.failure(RequestProgressFailureType.denied)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This account is not allowed to view this request.'),
      findsOneWidget,
    );
    expect(
      find.text('No history updates are available for this request yet.'),
      findsNothing,
    );
  });

  testWidgets('expired session leaves the detail flow for sign-in recovery', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailsApp(
        _FakeRepository.failure(RequestProgressFailureType.sessionExpired),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Session expired'), findsOneWidget);
  });

  testWidgets('unavailable API is not rendered as an empty history', (
    tester,
  ) async {
    await tester.pumpWidget(
      _detailsApp(
        _FakeRepository.failure(RequestProgressFailureType.unavailable),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Request details are temporarily unavailable.'),
      findsOneWidget,
    );
    expect(
      find.text('No history updates are available for this request yet.'),
      findsNothing,
    );
  });
}

Widget _detailsApp(RequestProgressRepository repository) => _app(
  BlocProvider(
    create: (_) =>
        RequestProgressBloc(repository)
          ..add(const RequestProgressRequested('request-42')),
    child: const RequestDetailsPage(user: _user, requestId: 'request-42'),
  ),
);

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.light,
  locale: const Locale('en'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
  onGenerateRoute: (settings) => MaterialPageRoute<void>(
    builder: (_) => const Scaffold(body: Text('Session expired')),
  ),
);

const _user = SessionUser(
  id: 'fictional-user',
  displayName: 'Demo Beneficiary',
  email: 'beneficiary@example.test',
  roles: ['Beneficiary'],
);

final _progress = RequestProgress(
  id: 'request-42',
  reference: 'REQ-2026-0042',
  status: 'InReview',
  description: 'Fictional food support',
  isMultiNeed: false,
  version: 'fictional-version',
  needs: [
    NeedProgress(
      id: null,
      service: 'Food support',
      standard: 'Monthly basket',
      requiredQuantity: 2,
      status: 'InReview',
      assignedQuantity: 2,
      acceptedQuantity: 1,
      remainingQuantity: 1,
      assignments: [
        RequestAssignment(
          id: 'referral-42',
          reference: 'REF-2026-0009',
          scopeDescription: 'Fictional portion',
          assignedQuantity: 2,
          acceptedQuantity: 1,
          status: 'Open',
          reports: [
            ParticipantReport(
              id: 'outcome-42',
              reference: 'OUT-2026-0005',
              reportedQuantity: 1,
              description: 'Fictional participant report',
              status: 'Submitted',
              submittedAt: null,
            ),
          ],
        ),
      ],
    ),
  ],
  history: [
    ProgressHistoryEvent(
      entityType: 'Request',
      entityId: 'request-42',
      action: 'Submitted',
      occurredAt: DateTime.utc(2026, 11, 18),
    ),
    ProgressHistoryEvent(
      entityType: 'Need',
      entityId: 'need-42',
      action: 'Accepted',
      occurredAt: DateTime.utc(2026, 11, 19),
    ),
  ],
);

class _FakeRepository implements RequestProgressRepository {
  _FakeRepository(this._progress, {this.failure});

  factory _FakeRepository.failure(RequestProgressFailureType failure) =>
      _FakeRepository(null, failure: failure);

  final RequestProgress? _progress;
  final RequestProgressFailureType? failure;

  @override
  Future<RequestProgress> load(String requestId) async {
    if (failure case final error?) throw RequestProgressFailure(error);
    return _progress!;
  }

  @override
  Future<void> respondToClarification({
    required RequestProgress progress,
    required String? needId,
    required String response,
  }) async {}
}

extension on RequestProgress {
  RequestProgress copyWith({List<ProgressHistoryEvent>? history}) =>
      RequestProgress(
        id: id,
        reference: reference,
        status: status,
        description: description,
        needs: needs,
        history: history ?? this.history,
        isMultiNeed: isMultiNeed,
        version: version,
        clarificationNotes: clarificationNotes,
      );
}
