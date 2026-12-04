import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/feed/application/share_to_chat.dart';
import 'package:hm_features/src/feed/presentation/share_sheet.dart';
import 'package:hm_features/src/pyq_vault/presentation/request_paper_sheet.dart';

class _Repo implements ShareToChatRepository {
  _Repo(this.list);
  final List<ShareTarget> list;
  final sent = <String>[];
  @override
  Future<List<ShareTarget>> targets() async => list;
  @override
  Future<void> send(ShareTarget t, ShareObject o, {String? note}) async =>
      sent.add('${t.id}:${o.id}');
}

Widget _wrap(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: HmTheme.light(),
        home: Scaffold(body: child),
      ),
    );

void main() {
  testWidgets('share sheet sends to a squad and offers Open chat', (t) async {
    final repo = _Repo(const [
      ShareTarget(id: 's1', name: 'Group 4 squad', isSquad: true),
    ]);
    await t.pumpWidget(
      _wrap(
        const ShareSheet(
          object: ShareObject(kind: 'post', id: 'p1', title: 'A post'),
        ),
        overrides: [shareToChatRepositoryProvider.overrideWithValue(repo)],
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(repo.sent, ['s1:p1']);
    expect(find.byKey(const Key('share-open-s1')), findsOneWidget);
  });

  testWidgets('request paper card opens the form and asks for a paper', (
    t,
  ) async {
    await t.pumpWidget(_wrap(const RequestPaperCard(examCode: 'TNPSC_G4')));
    await t.tap(find.byKey(const Key('request-paper-open')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('request-paper-send')));
    await t.pumpAndSettle();
    expect(find.textContaining('Say which paper'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });
}
