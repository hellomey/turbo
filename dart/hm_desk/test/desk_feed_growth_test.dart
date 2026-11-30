import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides,
) async {
  tester.view.physicalSize = const Size(1400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Desk feed: empty says so', (tester) async {
    await _pump(tester, const DeskFeedScreen(), [
      deskFeedProvider.overrideWith(
        (_) async => {
          'items': <Object>[],
          'nextCursor': null,
          'guidelines': <String>[],
        },
      ),
    ]);
    expect(find.text('No posts yet.'), findsOneWidget);
  });

  testWidgets(
    'Desk feed: posts show the display name; hidden ones have no Hide button',
    (tester) async {
      Map<String, Object?> post(String id, bool hidden) => {
        'id': id,
        'kind': 'doubt',
        'body': 'body $id',
        'trackCode': null,
        'authorName': 'Kavi',
        'likeCount': 2,
        'commentCount': 1,
        'hidden': hidden,
        'createdAt': '2026-11-30T10:00:00Z',
      };
      await _pump(tester, const DeskFeedScreen(), [
        deskFeedProvider.overrideWith(
          (_) async => {
            'items': [post('a', false), post('b', true)],
            'nextCursor': null,
            'guidelines': ['Be kind: no insults, bullying or harassment.'],
          },
        ),
      ]);
      expect(find.text('Kavi'), findsNWidgets(2));
      expect(find.text('Hidden'), findsOneWidget);
      expect(find.byKey(const Key('desk-post-a-hide')), findsOneWidget);
      expect(find.byKey(const Key('desk-post-b-hide')), findsNothing);
      await tester.tap(find.byKey(const Key('desk-post-a-hide')));
      await tester.pumpAndSettle();
      expect(
        find.text('Hide content: reason shown to the user'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Growth: real totals, zero series say nothing yet', (
    tester,
  ) async {
    Map<String, Object?> s(
      String key,
      String label,
      List<int> p, {
      bool peak = false,
    }) => {
      'key': key,
      'label': label,
      'points': p,
      'total': peak
          ? p.reduce((a, b) => a > b ? a : b)
          : p.reduce((a, b) => a + b),
      'totalKind': peak ? 'peak' : 'sum',
    };
    await _pump(tester, const GrowthScreen(), [
      deskGrowthProvider.overrideWith(
        (_) async => {
          'days': ['2026-11-29', '2026-11-30'],
          'series': [
            s('signups', 'Sign-ups', [3, 4]),
            s('activeLearners', 'Active learners', [5, 7], peak: true),
            s('posts', 'Posts', [0, 0]),
          ],
          'generatedAt': '2026-11-30T10:00:00Z',
        },
      ),
    ]);
    expect(find.byKey(const Key('growth-activeLearners')), findsOneWidget);
    expect(find.text('Busiest day'), findsOneWidget);
    expect(find.text('Nothing yet in these 30 days.'), findsOneWidget);
    expect(find.byType(GrowthBars), findsNWidgets(2));
  });
}
