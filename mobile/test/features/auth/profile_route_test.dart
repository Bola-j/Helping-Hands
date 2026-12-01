import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/app/app_routes.dart';
import 'package:mobile/features/auth/domain/session_user.dart';

void main() {
  testWidgets('profile route shows the signed-in user from its arguments', (
    tester,
  ) async {
    await tester.pumpWidget(const HelpingHandsApp());
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );

    navigator.pushNamed(AppRoutes.profile, arguments: _beneficiary);
    await tester.pumpAndSettle();

    expect(find.text('beneficiary@example.test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

const _beneficiary = SessionUser(
  id: 'user-1',
  displayName: 'Demo Beneficiary',
  email: 'beneficiary@example.test',
  roles: ['Beneficiary'],
);
