@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  int built = 0;

  @override
  Future<Map<String, dynamic>> deskMockCoverage() async => {
    'items': [
      {
        'examCode': 'exam-a',
        'examName': 'Exam A',
        'paperName': 'Practice test (not the official pattern)',
        'sections': [
          {'name': 'Practice questions', 'needed': 25, 'available': 12},
        ],
        'liveFull': 0,
        'liveFree': 0,
        'liveSectional': 0,
        'archived': 0,
        'practice': true,
        'missing':
            'Needs more reviewed questions: Practice questions 12 of 25.',
      },
    ],
  };

  @override
  Future<Map<String, dynamic>> deskBuildMocks({String? examCode}) async {
    built++;
    return {'done': false, 'created': 3, 'archived': 1};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Widget _app(_Api api, ThemeData theme, double scale) => ProviderScope(
  retry: (_, _) => null,
  overrides: [hmApiProvider.overrideWithValue(api)],
  child: MaterialApp(
    theme: theme,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const Scaffold(body: MocksDeskScreen()),
  ),
);

void main() {
  testWidgets('build mocks now reports what changed', (tester) async {
    tester.view.physicalSize = const Size(1200, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = _Api();
    await tester.pumpWidget(_app(api, HmTheme.light(), 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mocks-build')));
    await tester.pumpAndSettle();
    expect(api.built, 1);
    expect(
      find.text('Added 3 mocks, retired 1. Some exams are left: press again.'),
      findsOneWidget,
    );
    expect(
      find.text('Needs more reviewed questions: Practice questions 12 of 25.'),
      findsOneWidget,
    );
  });

  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('desk mocks golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(
          scale > 1 ? 900 : 1200,
          scale > 1 ? 2400 : 1300,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(_Api(), theme, scale));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MocksDeskScreen),
          matchesGoldenFile('goldens/desk_mocks_$name$suffix.png'),
        );
      });
    }
  }
}
