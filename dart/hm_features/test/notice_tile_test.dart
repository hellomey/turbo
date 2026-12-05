// r30: activity list grouping and the buttons on a row.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

NoticeView _n(String id, String kind, DateTime at, {bool read = false}) =>
    NoticeView.fromJson({
      'id': id,
      'kind': kind,
      'actorId': 'actor-$id',
      'title': 'Asha',
      'body': 'Asha and 4 others reacted to your post',
      'createdAt': at.toUtc().toIso8601String(),
      'read': read,
      'route': kind.startsWith('post_') ? '/post/p1' : null,
      'count': 5,
    });

class _Api implements HmApi {
  final answers = <String>[];

  /// What the server says about each person: `none`, `following` or `requested`. Default `none`.
  final states = <String, String>{};

  @override
  Future<Map<String, dynamic>> publicProfile(String userId) async => {
    'id': userId,
    'displayName': 'Asha',
    'followState': states[userId] ?? 'none',
    'followers': 0,
    'following': 0,
    'posts': 0,
  };

  @override
  Future<Map<String, dynamic>> answerFollowRequest(
    String userId, {
    required bool accept,
  }) async {
    answers.add('$userId:$accept');
    return {};
  }

  @override
  Future<Map<String, dynamic>> follow(String userId, bool on) async => {
    'followState': on ? 'following' : 'none',
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child, _Api api) => ProviderScope(
  overrides: [hmApiProvider.overrideWithValue(api)],
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (context, c) => HmToaster(child: c!),
    home: Scaffold(body: child),
  ),
);

void main() {
  final now = DateTime(2026, 12, 4, 15);

  test('rows fall into Today, This week and Earlier', () {
    final groups = groupNotices([
      _n('a', 'post_reaction', DateTime(2026, 12, 4, 9)),
      _n('b', 'post_reaction', DateTime(2026, 12, 1, 9)),
      _n('c', 'post_reaction', DateTime(2026, 11, 1, 9)),
    ], now);
    expect(groups.keys, NoticeGroup.values);
    expect(groups[NoticeGroup.today]!.single.id, 'a');
    expect(groups[NoticeGroup.thisWeek]!.single.id, 'b');
    expect(groups[NoticeGroup.earlier]!.single.id, 'c');
  });

  test('empty groups are left out', () {
    final groups = groupNotices([
      _n('a', 'post_reaction', DateTime(2026, 12, 4, 9)),
    ], now);
    expect(groups.keys, [NoticeGroup.today]);
  });

  testWidgets('Accept answers the request from the row', (tester) async {
    final api = _Api();
    final n = _n('r1', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-r1')));
    await tester.pump();
    expect(api.answers, ['actor-r1:true']);
    expect(find.byKey(const Key('notice-answered-r1')), findsOneWidget);
    expect(find.byKey(const Key('notice-accept-r1')), findsNothing);
  });

  testWidgets('Follow back turns into Following', (tester) async {
    final api = _Api();
    final n = _n('f1', 'new_follower', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.pump();
    expect(find.text('Follow back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-follow-f1')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('someone I already follow shows Following, not Follow back', (
    tester,
  ) async {
    final api = _Api()..states['actor-f2'] = 'following';
    final n = _n('f2', 'new_follower', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.pump();
    expect(find.text('Follow back'), findsNothing);
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('after Accept the row offers Follow back', (tester) async {
    final api = _Api();
    final n = _n('r2', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-r2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notice-answered-r2')), findsOneWidget);
    expect(find.text('Follow back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-follow-r2')));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('Reject leaves no Follow back', (tester) async {
    final api = _Api();
    final n = _n('r3', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-reject-r3')));
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsOneWidget);
    expect(find.text('Follow back'), findsNothing);
  });

  testWidgets('an unread row shows a dot', (tester) async {
    final n = _n('p1', 'post_reaction', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), _Api()));
    expect(find.byKey(const Key('notice-dot-p1')), findsOneWidget);
  });
}
