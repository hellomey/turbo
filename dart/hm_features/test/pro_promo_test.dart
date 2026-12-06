import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Test fixtures only: a plan view for a free and a Pro learner.
SubscriptionView _plan(String plan) => SubscriptionView.fromJson({
  'plan': plan,
  'proUntil': null,
  'sparks': 0,
  'purchases': <Object>[],
  'autopay': <Object>[],
});

Override _subscription(String plan) =>
    subscriptionProvider.overrideWith((ref) async => _plan(plan));

void main() {
  Future<Harness> pump(
    WidgetTester tester,
    Widget child, {
    List<Override> extra = const [],
    FakeProfileRepository? profile,
  }) async {
    final h = Harness(extra: extra, profile: profile);
    await tester.pumpWidget(h.app(Scaffold(body: child)));
    await tester.pumpAndSettle();
    return h;
  }

  group('side sheet Pro card', () {
    testWidgets('free learner sees HeyMey Pro with See Pro and it opens Pro', (
      tester,
    ) async {
      var opened = 0;
      await pump(
        tester,
        ProfileSideSheet(links: SideSheetLinks(onSubscription: () => opened++)),
        extra: [_subscription('free')],
      );
      expect(find.byKey(const Key('sheet-pro')), findsOneWidget);
      expect(find.text('HeyMey Pro'), findsOneWidget);
      expect(find.text('See Pro'), findsOneWidget);
      expect(find.text('Your Pro plan'), findsNothing);
      await tester.tap(find.byKey(const Key('sheet-pro')));
      await tester.pump();
      expect(opened, 1);
    });

    testWidgets('Pro learner sees Your Pro plan', (tester) async {
      await pump(
        tester,
        ProfileSideSheet(links: SideSheetLinks(onSubscription: () {})),
        extra: [_subscription('pro')],
      );
      expect(find.byKey(const Key('sheet-pro')), findsOneWidget);
      expect(find.text('Your Pro plan'), findsOneWidget);
      expect(find.text('See Pro'), findsNothing);
    });

    testWidgets('a guest sees no Pro card', (tester) async {
      final profile = FakeProfileRepository()
        ..user = const MeInfo(
          id: 'g-1',
          email: null,
          calmMode: false,
          roles: ['ASPIRANT'],
          isGuest: true,
        );
      await pump(
        tester,
        ProfileSideSheet(links: SideSheetLinks(onSubscription: () {})),
        extra: [_subscription('free')],
        profile: profile,
      );
      expect(find.byKey(const Key('sheet-pro')), findsNothing);
    });
  });

  group('Today Pro tile', () {
    testWidgets('shows for a free learner with Not now before See Pro', (
      tester,
    ) async {
      await pump(tester, const ProTodayTile(), extra: [_subscription('free')]);
      expect(find.byKey(const Key('pro-today-tile')), findsOneWidget);
      final notNow = tester.getTopLeft(
        find.byKey(const Key('pro-today-not-now')),
      );
      final seePro = tester.getTopLeft(
        find.byKey(const Key('pro-today-see-pro')),
      );
      expect(notNow.dx < seePro.dx || notNow.dy < seePro.dy, isTrue);
      final notNowSize = tester.getSize(
        find.byKey(const Key('pro-today-not-now')),
      );
      final seeProSize = tester.getSize(
        find.byKey(const Key('pro-today-see-pro')),
      );
      expect(notNowSize.width >= seeProSize.width, isTrue);
    });

    testWidgets('shows real practice use when the server sent it', (
      tester,
    ) async {
      await pump(
        tester,
        const ProTodayTile(),
        extra: [
          _subscription('free'),
          myLimitsProvider.overrideWith(
            (ref) async => MyLimitsView.fromJson(const {
              'pro': false,
              'level': 2,
              'levelGate': 10,
              'limits': [
                {
                  'feature': 'practice',
                  'limit': 15,
                  'used': 4,
                  'period': 'day',
                  'reached': false,
                },
              ],
            }),
          ),
        ],
      );
      expect(find.text('Free practice used: 4 of 15 today.'), findsOneWidget);
    });

    testWidgets('shows no numbers when usage is unknown', (tester) async {
      await pump(tester, const ProTodayTile(), extra: [_subscription('free')]);
      expect(find.byKey(const Key('pro-today-usage')), findsNothing);
    });

    testWidgets('is hidden for a Pro learner', (tester) async {
      await pump(tester, const ProTodayTile(), extra: [_subscription('pro')]);
      expect(find.byKey(const Key('pro-today-tile')), findsNothing);
    });

    testWidgets('is hidden after Not now and the time is stored', (
      tester,
    ) async {
      final kv = MemoryKeyValue();
      await pump(
        tester,
        ProviderScope(
          overrides: [secureKeyValueProvider.overrideWithValue(kv)],
          child: const ProTodayTile(),
        ),
        extra: [_subscription('free')],
      );
      await tester.tap(find.byKey(const Key('pro-today-not-now')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-today-tile')), findsNothing);
      expect(await kv.read('hm.pro_tile.dismissed_at'), isNotNull);
    });

    testWidgets('stays hidden within 7 days and returns after 7 days', (
      tester,
    ) async {
      final recent = MemoryKeyValue();
      await recent.write(
        'hm.pro_tile.dismissed_at',
        fixedNow.subtract(const Duration(days: 3)).toUtc().toIso8601String(),
      );
      await pump(
        tester,
        ProviderScope(
          overrides: [secureKeyValueProvider.overrideWithValue(recent)],
          child: const ProTodayTile(),
        ),
        extra: [_subscription('free')],
      );
      expect(find.byKey(const Key('pro-today-tile')), findsNothing);

      final old = MemoryKeyValue();
      await old.write(
        'hm.pro_tile.dismissed_at',
        fixedNow.subtract(const Duration(days: 8)).toUtc().toIso8601String(),
      );
      await pump(
        tester,
        ProviderScope(
          overrides: [secureKeyValueProvider.overrideWithValue(old)],
          child: const ProTodayTile(),
        ),
        extra: [_subscription('free')],
      );
      expect(find.byKey(const Key('pro-today-tile')), findsOneWidget);
    });
  });

  group('top bar Pro chip', () {
    testWidgets('shows for a free learner and opens Pro', (tester) async {
      var opened = 0;
      await pump(
        tester,
        ProTopBarChip(onOpen: () => opened++),
        extra: [_subscription('free')],
      );
      expect(find.byKey(const Key('home-pro-chip')), findsOneWidget);
      expect(find.text('Pro'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home-pro-chip')));
      expect(opened, 1);
    });

    testWidgets('is hidden for a Pro learner', (tester) async {
      await pump(
        tester,
        ProTopBarChip(onOpen: () {}),
        extra: [_subscription('pro')],
      );
      expect(find.byKey(const Key('home-pro-chip')), findsNothing);
    });
  });

  testWidgets('ProLockedHint shows its line and taps', (tester) async {
    var taps = 0;
    await pump(
      tester,
      ProLockedHint(label: 'Pro adds Listen.', onTap: () => taps++),
    );
    expect(find.text('Pro adds Listen.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pro-locked-hint')));
    expect(taps, 1);
  });
}
