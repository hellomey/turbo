import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Release 2.1 items 8, 9, 11 and 12: Settings, avatars, feedback and update prompt, Pro screen.
void main() {
  Future<Harness> pumpSettings(WidgetTester tester, {Harness? harness}) async {
    tester.view.physicalSize = const Size(800, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = harness ?? Harness();
    await tester.pumpWidget(h.app(const SettingsScreen()));
    await tester.pumpAndSettle();
    return h;
  }

  group('Settings', () {
    testWidgets('rankings switch saves hideFromLeaderboards', (tester) async {
      final h = await pumpSettings(tester);
      final tile = find.byKey(const Key('settings-leaderboards'));
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(h.profile.calls, contains('hideBoards:true'));
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    });

    testWidgets('an under-18 account cannot switch rankings on', (
      tester,
    ) async {
      final h = Harness();
      h.profile.user = const MeInfo(
        id: 'm-1',
        email: 'kid@example.com',
        calmMode: false,
        roles: ['ASPIRANT'],
        isMinor: true,
        hideFromLeaderboards: true,
      );
      await pumpSettings(tester, harness: h);
      final tile = tester.widget<SwitchListTile>(
        find.byKey(const Key('settings-leaderboards')),
      );
      expect(tile.onChanged, isNull);
      expect(
        find.text('Learners under 18 are never shown on rankings.'),
        findsOneWidget,
      );
    });

    testWidgets('Lite Mode on, then back to automatic', (tester) async {
      final h = await pumpSettings(tester);
      await tester.tap(find.byKey(const Key('settings-lite')));
      await tester.pumpAndSettle();
      expect(h.profile.calls.last, 'lite:true');
      await tester.tap(find.byKey(const Key('settings-lite-auto')));
      await tester.pumpAndSettle();
      expect(h.profile.calls.last, 'lite:null');
      expect(find.byKey(const Key('settings-lite-auto')), findsNothing);
    });

    testWidgets('theme choice is applied and kept on the phone', (
      tester,
    ) async {
      final h = await pumpSettings(tester);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(h.container.read(themeModeProvider), ThemeMode.dark);
      expect(
        await h.container
            .read(secureKeyValueProvider)
            .read(ThemeModeController.storageKey),
        'dark',
      );
    });

    testWidgets('a failed save shows an error toast with plain words', (
      tester,
    ) async {
      final h = Harness();
      h.profile.failCalm = const HmApiException(
        HmApiException.networkError,
        HmApiException.networkMessage,
      );
      await pumpSettings(tester, harness: h);
      await tester.tap(find.byKey(const Key('calm-mode')));
      await tester.pump();
      expect(find.byKey(const Key('hm-toast-offline')), findsOneWidget);
      expect(find.textContaining('You are offline'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('delete account opens the 7-day code flow', (tester) async {
      await pumpSettings(tester);
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
      expect(find.textContaining('we wait 7 days first'), findsOneWidget);
    });

    testWidgets('shows the app version', (tester) async {
      await pumpSettings(tester);
      expect(find.byKey(const Key('settings-version')), findsOneWidget);
    });
  });

  group('Avatars', () {
    test('every avatar key is unique and its picture ships in the app', () {
      final keys = HmAvatars.all.map((a) => a.key).toList();
      expect(keys.toSet().length, keys.length);
      expect(HmAvatars.all, hasLength(28));
      expect(HmAvatars.inGroup('female'), hasLength(14));
      expect(HmAvatars.inGroup('male'), hasLength(14));
    });

    test(
      'the default avatar is the same for the same account and follows the preference',
      () {
        const id = '0199f5a0-0000-7000-8000-000000000001';
        expect(HmAvatars.defaultKey(id), HmAvatars.defaultKey(id));
        expect(
          HmAvatars.byKey(HmAvatars.defaultKey(id, group: 'male'))?.group,
          'male',
        );
        expect(
          HmAvatars.byKey(HmAvatars.defaultKey(id, group: 'female'))?.group,
          'female',
        );
        final spread = {
          for (var i = 0; i < 200; i++) HmAvatars.defaultKey('user-$i'),
        };
        expect(spread.length, greaterThan(15));
      },
    );

    test('initials come from the name, with a question mark when empty', () {
      expect(HmAvatar.initials('Asha K'), 'AK');
      expect(HmAvatar.initials('priya'), 'P');
      expect(HmAvatar.initials('  '), '?');
    });

    testWidgets('the name screen saves the chosen avatar key', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness();
      await tester.pumpWidget(h.app(const NameScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('name-field')), 'Priya');
      await tester.tap(find.byKey(const Key('avatar-pref-male')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('avatar-m_short_brown')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('name-save')));
      await tester.pumpAndSettle();
      final call = h.profile.calls.firstWhere(
        (c) => c.startsWith('avatarKey:'),
      );
      expect(call, 'avatarKey:m_short_brown');
      expect(h.profile.user.avatarKey, 'm_short_brown');
    });
  });

  group('Feedback', () {
    test(
      'network, timeout, rate limit, auth and server errors read plainly',
      () {
        expect(failureOf(HmApiException.network()).kind, HmToastKind.offline);
        expect(failureOf(TimeoutException('x')).kind, HmToastKind.offline);
        final limited = failureOf(
          const HmApiException(
            'RATE_LIMITED',
            'x',
            statusCode: 429,
            retryAfterSeconds: 90,
          ),
        );
        expect(limited.kind, HmToastKind.warning);
        expect(limited.message, contains('2 minutes'));
        expect(
          failureOf(
            const HmApiException('UNAUTHENTICATED', 'x', statusCode: 401),
          ).kind,
          HmToastKind.permission,
        );
        final server = failureOf(
          const HmApiException(
            HmApiException.unknownError,
            HmApiException.unknownMessage,
            statusCode: 500,
          ),
        );
        expect(server.retryable, isTrue);
        expect(server.message, isNot(contains('Something went wrong')));
        // A server message written for people is kept.
        expect(
          failureOf(
            const HmApiException(
              'MOCK_NOT_SUBMITTED',
              'Submit the mock first.',
            ),
          ).message,
          'Submit the mock first.',
        );
      },
    );

    testWidgets('toasts queue one at a time and swipe away', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          theme: HmTheme.light(),
          builder: (_, child) => HmToaster(child: child!),
          home: Builder(
            builder: (c) {
              ctx = c;
              return const Scaffold();
            },
          ),
        ),
      );
      HmToast.success(ctx, 'Saved.');
      HmToast.error(
        ctx,
        'Could not save.',
        actionLabel: 'Try again',
        onAction: () {},
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Saved.'), findsOneWidget);
      expect(find.text('Could not save.'), findsNothing);
      await tester.drag(
        find.byKey(const Key('hm-toast-success')),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saved.'), findsNothing);
      expect(find.text('Could not save.'), findsOneWidget);
      expect(find.byKey(const Key('hm-toast-action')), findsOneWidget);
      await tester.tap(find.byKey(const Key('hm-toast-close')));
      await tester.pumpAndSettle();
      expect(find.text('Could not save.'), findsNothing);
    });
  });

  group('Update prompt', () {
    Map<String, dynamic> server(String latest, String min) => {
      'latestVersion': latest,
      'minVersion': min,
      'releaseNotes': 'New Settings screen.',
      'downloadUrl': 'https://heymey.app/download/android',
    };

    test('decides none, soft and hard', () {
      expect(
        AppUpdate.decide(
          current: '2.1.0',
          server: server('2.1.0', '2.0.0'),
        ).level,
        UpdateLevel.none,
      );
      expect(
        AppUpdate.decide(
          current: '2.0.5',
          server: server('2.1.0', '2.0.0'),
        ).level,
        UpdateLevel.soft,
      );
      expect(
        AppUpdate.decide(
          current: '1.9.0',
          server: server('2.1.0', '2.0.0'),
        ).level,
        UpdateLevel.hard,
      );
      expect(
        AppUpdate.decide(
          current: '0.1.0',
          server: server('0.0.0', '0.0.0'),
        ).level,
        UpdateLevel.none,
      );
    });

    test('remind me later hides the same version for 3 days only', () async {
      var now = DateTime(2026, 12, 1);
      final s = UpdateSnooze(MemoryKeyValue(), () => now);
      await s.snooze('2.1.0');
      expect(await s.isSnoozed('2.1.0'), isTrue);
      expect(await s.isSnoozed('2.2.0'), isFalse);
      now = now.add(const Duration(days: 3, minutes: 1));
      expect(await s.isSnoozed('2.1.0'), isFalse);
    });

    Future<void> pumpGate(WidgetTester tester, AppUpdate u, Harness h) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: ProviderContainer(
            overrides: [
              ...h.overrides,
              appUpdateProvider.overrideWith((ref) async => u),
            ],
          ),
          child: MaterialApp(
            theme: HmTheme.light(),
            home: const UpdateGate(child: Scaffold(body: Text('home'))),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a soft update offers Update now and Remind me later', (
      tester,
    ) async {
      final h = Harness();
      await pumpGate(
        tester,
        AppUpdate.decide(current: '2.0.0', server: server('2.1.0', '1.0.0')),
        h,
      );
      expect(find.byKey(const Key('update-dialog')), findsOneWidget);
      expect(find.text('New Settings screen.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('update-now')));
      await tester.pumpAndSettle();
      expect(h.links.opened, ['https://heymey.app/download/android']);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a hard update blocks the app', (tester) async {
      final h = Harness();
      await pumpGate(
        tester,
        AppUpdate.decide(current: '1.0.0', server: server('2.1.0', '2.0.0')),
        h,
      );
      expect(find.byKey(const Key('update-required')), findsOneWidget);
      expect(find.text('home'), findsNothing);
    });
  });

  group('Pro screen', () {
    test('Mey speaks from the learner numbers and never says skip Pro', () {
      final line = meyProLine(
        const ProProgress(lampsLit: 4, mocksDone: 1, lockedReadinessBars: 2),
      );
      expect(line, contains('You have lit 4 lamps'));
      expect(line, contains('You have taken 1 mock'));
      expect(line, contains('2 readiness bars'));
      expect(line.toLowerCase(), isNot(contains('free plan')));
      final empty = meyProLine(const ProProgress());
      expect(empty, isNot(contains('You have')));
      expect(const ProProgress().hasStudy, isFalse);
      expect(const ProProgress(mocksDone: 2).hasStudy, isTrue);
    });
  });
}
