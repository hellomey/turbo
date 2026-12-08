import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

const _uid = '0193a000-0000-7000-8000-000000000901';

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        staffListProvider.overrideWith(
          (_) async => [
            {
              'userId': _uid,
              'email': 'asha@heymey.app',
              'roles': [
                {'role': 'REVIEWER', 'grantedAt': '2026-12-01T00:00:00.000Z'},
              ],
              'disabled': false,
            },
          ],
        ),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: const Scaffold(body: StaffScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the team shows plain role chips, the sign-up hint and the matrix link',
    (tester) async {
      await _pump(tester);
      expect(find.text('Reviewer'), findsWidgets);
      expect(find.byKey(const Key('staff-hint')), findsOneWidget);
      expect(find.textContaining('authenticator app (TOTP)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('staff-matrix')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('role-matrix')), findsOneWidget);
      expect(find.text('Who can do what'), findsWidgets);
    },
  );

  testWidgets(
    'a preset picks its role and Add stays off until a role is chosen',
    (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('staff-add')));
      await tester.pumpAndSettle();
      FilledButton add() =>
          tester.widget(find.byKey(const Key('staff-add-confirm')));
      expect(add().onPressed, isNull);
      await tester.tap(find.byKey(const Key('staff-preset-REVIEWER')));
      await tester.pumpAndSettle();
      expect(add().onPressed, isNotNull);
    },
  );

  testWidgets('granting Admin shows a warning and needs a tick', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('staff-add')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('staff-role-ADMIN')));
    await tester.tap(find.byKey(const Key('staff-role-ADMIN')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('staff-admin-warning')), findsOneWidget);
    FilledButton add() =>
        tester.widget(find.byKey(const Key('staff-add-confirm')));
    expect(add().onPressed, isNull);
    await tester.tap(find.byKey(const Key('staff-admin-confirm')));
    await tester.pumpAndSettle();
    expect(add().onPressed, isNotNull);
  });

  testWidgets('Add role on a member fixes the email', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('staff-$_uid-add-role')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('staff-email')),
    );
    expect(field.readOnly, isTrue);
    expect(field.controller!.text, 'asha@heymey.app');
  });
}
