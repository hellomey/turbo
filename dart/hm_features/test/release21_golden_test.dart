@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Release 2.1 goldens: Settings, the Pro screen and the update screens, in light and dark at 100% and 200% text.
/// Regenerate on Linux (CI renders there): flutter test --update-goldens --tags golden test/release21_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  const scales = [(1.0, ''), (2.0, '_200')];

  // Test fixture only: a sample catalogue so the layout can be drawn.
  const catalogue = StoreCatalogue(
    products: [
      ProductView(
        id: 'pro_30',
        kind: 'pro',
        title: 'Pro for 30 days',
        description: 'Pay once.',
        pricePaise: 9900,
        days: 30,
        sparks: null,
        badge: null,
        recurring: false,
      ),
    ],
    gstNote: 'Prices include 18% GST.',
    live: false,
  );

  final update = AppUpdate.decide(
    current: '2.0.0',
    server: {
      'latestVersion': '2.1.0',
      'minVersion': '2.1.0',
      'releaseNotes': 'A new Settings screen and avatars you can change.',
      'downloadUrl': 'https://heymey.app/download/android',
    },
  );

  final screens = <(String, Size, Widget Function(), List<Override>)>[
    ('settings', const Size(412, 1800), () => const SettingsScreen(), []),
    (
      'pro',
      const Size(412, 1900),
      () => const StoreScreen(),
      [
        catalogueProvider.overrideWith((ref) async => catalogue),
        subscriptionProvider.overrideWith(
          (ref) async => SubscriptionView.fromJson(const {
            'plan': 'free',
            'proUntil': null,
            'sparks': 0,
            'purchases': <Object>[],
            'autopay': <Object>[],
          }),
        ),
        proProgressProvider.overrideWith(
          (ref) async => const ProProgress(
            lampsLit: 4,
            lampsTotal: 120,
            focusSecondsThisMonth: 5 * 3600 + 20 * 60,
            studyDaysThisMonth: 3,
            mocksDone: 1,
            accountDays: 6,
          ),
        ),
      ],
    ),
    (
      'update_required',
      const Size(412, 915),
      () => UpdateRequiredScreen(update: update),
      [],
    ),
    (
      'update_dialog',
      const Size(412, 915),
      () => Scaffold(body: UpdateDialog(update: update)),
      [],
    ),
  ];

  for (final (screen, size, build, overrides) in screens) {
    for (final (name, theme) in themes) {
      for (final (scale, suffix) in scales) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(
            size.width,
            size.height * (scale > 1 ? 1.8 : 1),
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness(extra: overrides);
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: build(),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r21_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
