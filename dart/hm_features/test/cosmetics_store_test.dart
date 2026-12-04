import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

Map<String, dynamic> _item(
  String key,
  String kind, {
  String rule = 'free',
  bool owned = true,
  bool equipped = false,
  bool canBuy = false,
  int? points,
  int? sparks,
  String? reason,
}) => {
  'key': key,
  'kind': kind,
  'name': key,
  'description': '',
  'rarity': 'common',
  'unlockRule': rule,
  'pricePoints': points,
  'priceSparks': sparks,
  'palette': ['#112233', '#445566'],
  'owned': owned,
  'equipped': equipped,
  'canBuy': canBuy,
  'lockedReason': reason,
};

CosmeticCatalogueView _cat({int points = 200, int sparks = 10}) =>
    CosmeticCatalogueView.fromJson({
      'items': [
        _item('frame_free', 'frame', equipped: true),
        _item(
          'frame_pts',
          'frame',
          rule: 'points',
          owned: false,
          canBuy: true,
          points: 150,
          reason: 'Costs 150 Points',
        ),
        _item(
          'theme_sp',
          'theme',
          rule: 'sparks',
          owned: false,
          canBuy: true,
          sparks: 50,
          reason: 'Costs 50 Sparks',
        ),
        _item(
          'frame_lvl',
          'frame',
          rule: 'xp_level',
          owned: false,
          reason: 'Reach level 5',
        ),
      ],
      'points': points,
      'sparks': sparks,
      'level': 2,
      'equipped': {'frame': 'frame_free'},
    });

class _Api implements HmApi {
  final calls = <String>[];
  @override
  Future<Map<String, dynamic>> buyCosmetic(String key) async {
    calls.add('buy:$key');
    return {};
  }

  @override
  Future<Map<String, dynamic>> equipCosmetic(String kind, String? key) async {
    calls.add('equip:$kind:$key');
    return {};
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<_Api> _pump(
  WidgetTester t,
  Future<CosmeticCatalogueView> Function() load,
) async {
  t.view.physicalSize = const Size(900, 3000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = _Api();
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        hmApiProvider.overrideWithValue(api),
        cosmeticsProvider.overrideWith((ref) => load()),
      ],
      child: MaterialApp(theme: HmTheme.light(), home: const CosmeticsScreen()),
    ),
  );
  await t.pumpAndSettle();
  return api;
}

void main() {
  proBackgroundTests();
  testWidgets('shows owned, buyable and locked items with plain reasons', (
    t,
  ) async {
    await _pump(t, () async => _cat());
    expect(find.byKey(const Key('equip-frame_free')), findsOneWidget);
    expect(find.text('Take off'), findsOneWidget);
    expect(find.byKey(const Key('buy-frame_pts')), findsOneWidget);
    expect(find.text('Reach level 5'), findsOneWidget);
    // 10 Sparks against a 50 Sparks price: the button is off and the gap is said plainly.
    expect(find.byKey(const Key('short-theme_sp')), findsOneWidget);
  });

  testWidgets('buying with Points calls the server once', (t) async {
    final api = await _pump(t, () async => _cat());
    await t.tap(find.byKey(const Key('buy-frame_pts')));
    await t.pumpAndSettle();
    expect(api.calls, ['buy:frame_pts']);
  });

  testWidgets('a Sparks purchase asks first and "Not now" buys nothing', (
    t,
  ) async {
    final api = await _pump(t, () async => _cat(sparks: 80));
    await t.tap(find.byKey(const Key('buy-theme_sp')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sparks-not-now')));
    await t.pumpAndSettle();
    expect(api.calls, isEmpty);
    await t.tap(find.byKey(const Key('buy-theme_sp')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sparks-confirm')));
    await t.pumpAndSettle();
    expect(api.calls, ['buy:theme_sp']);
  });

  testWidgets('taking an item off sends a null key', (t) async {
    final api = await _pump(t, () async => _cat());
    await t.tap(find.byKey(const Key('equip-frame_free')));
    await t.pumpAndSettle();
    expect(api.calls, ['equip:frame:null']);
  });

  testWidgets('an offline load shows a retry, not a blank screen', (t) async {
    await _pump(t, () async => throw HmApiException.network());
    expect(find.text('Try again'), findsOneWidget);
  });
}

CosmeticCatalogueView _withBackgrounds({required bool pro}) =>
    CosmeticCatalogueView.fromJson({
      'items': [
        {
          'key': 'frame_crown',
          'kind': 'frame',
          'name': 'Lamp crown',
          'description': '',
          'rarity': 'legendary',
          'unlockRule': 'sparks',
          'priceSparks': 150,
          'palette': ['#B8860B', '#FFE08A', '#FFF6D6'],
          'owned': false,
          'equipped': false,
          'canBuy': true,
          'proOnly': false,
          'lockedReason': 'Costs 150 Sparks',
        },
        {
          'key': 'bg_aurora',
          'kind': 'background',
          'name': 'Aurora ink',
          'description': 'Slow light.',
          'rarity': 'epic',
          'unlockRule': 'free',
          'collection': 'aurora',
          'palette': ['#0F2A3D', '#3DDC97', '#4F8CFF'],
          'owned': pro,
          'equipped': false,
          'canBuy': false,
          'proOnly': true,
          'lockedReason': pro ? null : 'Part of HeyMey Pro',
        },
      ],
      'points': 0,
      'sparks': 200,
      'level': 2,
      'equipped': <String, String>{},
    });

void proBackgroundTests() {
  testWidgets('a Pro background shows a Pro badge and a tier mark', (t) async {
    await _pump(t, () async => _withBackgrounds(pro: false));
    expect(find.byKey(const Key('pro-badge')), findsOneWidget);
    expect(find.text('Legendary'), findsOneWidget);
    expect(find.text('Backgrounds'), findsOneWidget);
  });

  testWidgets(
    'a free learner is offered Pro, can say Not now, and nothing is sent',
    (t) async {
      final api = await _pump(t, () async => _withBackgrounds(pro: false));
      await t.tap(find.byKey(const Key('get-pro-bg_aurora')));
      await t.pumpAndSettle();
      expect(find.text('Aurora ink is part of Pro'), findsOneWidget);
      await t.tap(find.byKey(const Key('pro-ask-not-now')));
      await t.pumpAndSettle();
      expect(api.calls, isEmpty);
      expect(find.byKey(const Key('pro-ask-see')), findsNothing);
    },
  );

  testWidgets('a Pro learner puts a background on with one tap', (t) async {
    final api = await _pump(t, () async => _withBackgrounds(pro: true));
    await t.tap(find.byKey(const Key('equip-bg_aurora')));
    await t.pumpAndSettle();
    expect(api.calls, ['equip:background:bg_aurora']);
  });

  testWidgets('try on previews on the hero avatar and sends nothing', (
    t,
  ) async {
    final api = await _pump(t, () async => _withBackgrounds(pro: false));
    await t.tap(find.byKey(const Key('tryon-bg_aurora')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('trying-on')), findsOneWidget);
    expect(find.text('Trying on Aurora ink'), findsOneWidget);
    await t.tap(find.byKey(const Key('tryon-bg_aurora')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('trying-on')), findsNothing);
    expect(api.calls, isEmpty);
  });
}
