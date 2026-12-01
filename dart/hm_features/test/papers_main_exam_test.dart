// r21 personalisation: the papers screen opens on the learner's main exam, never on a fixed TNPSC exam.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

class _FakeApi implements HmApi {
  final asked = <String?>[];

  @override
  Future<List<Map<String, dynamic>>> listPapers({
    String? examCode,
    int? year,
  }) async {
    asked.add(examCode);
    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> listExams() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('an SSC CGL learner sees SSC CGL papers first', (tester) async {
    final api = _FakeApi();
    final study = FakeStudyRepository()..main = 'ssc-cgl';
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          hmApiProvider.overrideWithValue(api),
          studyRepositoryProvider.overrideWithValue(study),
        ],
        child: MaterialApp(theme: HmTheme.light(), home: const PapersScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(api.asked, contains('ssc-cgl'));
    expect(api.asked, isNot(contains('tnpsc-group-4')));
    expect(find.textContaining('TNPSC'), findsNothing);
  });
}
