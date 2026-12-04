import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../social/presentation/follow_state_button.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart' show FollowState, PersonView;
import '../../study_map/application/study_providers.dart';
import '../../study_map/domain/study_map_view.dart';
import 'feed_screens.dart';
import 'post_card.dart';

/// Search (release 2.1): People by display name and Posts by words or exam, in two tabs. Results come as you
/// type (after 2 letters, with a short pause so every key press is not a request). Each tab keeps its own
/// loading, empty, error and offline state.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialTab = 0});

  /// 0 People, 1 Posts.
  final int initialTab;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _q = TextEditingController();
  late final _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab,
  );
  Timer? _debounce;
  SearchResults _results = const SearchResults();
  String _searched = '';
  bool _busy = false;
  Object? _error;
  int _seq = 0;
  final _followState = <String, FollowState>{};
  final _followBusy = <String>{};

  static const pause = Duration(milliseconds: 350);

  @override
  void dispose() {
    _debounce?.cancel();
    _tabs.dispose();
    _q.dispose();
    super.dispose();
  }

  void _changed(String v) {
    _debounce?.cancel();
    final term = v.trim();
    if (term.length < 2) {
      setState(() {
        _results = const SearchResults();
        _searched = '';
        _error = null;
        _busy = false;
      });
      return;
    }
    _debounce = Timer(pause, () => _run(term));
  }

  Future<void> _run(String term) async {
    final mine = ++_seq;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = SearchResults.fromJson(
        await ref.read(hmApiProvider).search(term),
      );
      if (!mounted || mine != _seq) return;
      setState(() {
        _results = r;
        _searched = term;
      });
    } on Object catch (e) {
      if (!mounted || mine != _seq) return;
      setState(() => _error = e);
    }
    if (mounted && mine == _seq) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final short = _q.text.trim().length < 2;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('search-input'),
          controller: _q,
          autofocus: true,
          onChanged: _changed,
          textInputAction: TextInputAction.search,
          onSubmitted: (v) {
            _debounce?.cancel();
            if (v.trim().length >= 2) _run(v.trim());
          },
          decoration: const InputDecoration(
            hintText: 'Search learners and posts',
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_q.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _q.clear();
                _changed('');
              },
            ),
        ],
        bottom: TabBar(
          key: const Key('search-tabs'),
          controller: _tabs,
          tabs: [
            Tab(text: _count('People', _results.people.length, short)),
            Tab(text: _count('Posts', _results.posts.length, short)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_busy)
            const LinearProgressIndicator(semanticsLabel: 'Searching')
          else
            const SizedBox(height: 4),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_people(short), _posts(short)],
            ),
          ),
        ],
      ),
    );
  }

  String _count(String label, int n, bool short) =>
      short || _searched.isEmpty ? label : '$label ($n${n >= 20 ? '+' : ''})';

  /// Fills the box with a suggested topic and searches posts for it (release 2.3: no empty dead end).
  void _suggest(String term) {
    _q.text = term;
    _q.selection = TextSelection.collapsed(offset: term.length);
    _debounce?.cancel();
    _tabs.animateTo(1);
    _run(term);
  }

  Widget? _state(bool short, bool empty, String what) {
    if (short) {
      return SearchSuggestions(
        title: what == 'people' ? 'Find your mates' : 'Find posts',
        message: what == 'people'
            ? 'Type at least 2 letters of a display name, or look at posts on a topic from your exam.'
            : 'Type at least 2 letters, or start with a topic from your exam.',
        onPick: _suggest,
      );
    }
    if (_error != null && empty) {
      return HmErrorView(
        message: messageOf(_error!),
        onRetry: () => _run(_q.text.trim()),
      );
    }
    if (empty && !_busy && _searched.isNotEmpty) {
      return SearchSuggestions(
        title: what == 'people' ? 'No one found' : 'No posts found',
        message: what == 'people'
            ? 'Try another spelling, or look at posts on a topic from your exam.'
            : 'Try a shorter word, or one of these topics from your exam.',
        onPick: _suggest,
        exclude: _searched,
      );
    }
    return null;
  }

  Future<void> _toggle(PersonView p) async {
    final current = _followState[p.id] ?? p.followState;
    setState(() => _followBusy.add(p.id));
    final toast = HmToast.of(context);
    try {
      final next = await toggleFollow(ref.read(hmApiProvider), p.id, current);
      if (mounted) setState(() => _followState[p.id] = next);
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _followBusy.remove(p.id));
    }
  }

  Widget _people(bool short) {
    final list = _results.people;
    final state = _state(short, list.isEmpty, 'people');
    if (state != null) return state;
    return ListView(
      key: const Key('search-people'),
      children: [
        for (final p in list)
          ListTile(
            leading: HmAvatar(
              avatarKey: p.avatarKey,
              name: p.name,
              size: 40,
              ring: false,
            ),
            title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: FollowStateButton(
              key: Key('search-follow-${p.id}'),
              state: _followState[p.id] ?? p.followState,
              name: p.name,
              busy: _followBusy.contains(p.id),
              onPressed: () => _toggle(p),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PublicProfileScreen(userId: p.id),
              ),
            ),
          ),
      ],
    );
  }

  Widget _posts(bool short) {
    final list = _results.posts;
    final state = _state(short, list.isEmpty, 'posts');
    if (state != null) return state;
    return ListView(
      key: const Key('search-posts'),
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        for (final p in list)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: PostCard(post: p),
          ),
        if (list.length >= 20)
          Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: Text(
              'Showing the 20 newest matches. Add a word to narrow it down.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// An empty search never ends in a blank page: topics from the learner's own exam, in syllabus order, one tap
/// to search posts about them. With no exam (or the map not loaded) it shows only the hint.
class SearchSuggestions extends ConsumerWidget {
  const SearchSuggestions({
    super.key,
    required this.title,
    required this.message,
    required this.onPick,
    this.exclude,
  });

  final String title;
  final String message;
  final ValueChanged<String> onPick;

  /// The term already searched, left out of the list.
  final String? exclude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(mainExamCodeProvider).value;
    final map = exam == null ? null : ref.watch(studyMapProvider(exam)).value;
    final picks = map == null
        ? const <String>[]
        : suggestedTopics(map, exclude: exclude);
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const Key('search-suggestions'),
      padding: const EdgeInsets.all(HmSpace.xl),
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
        ),
        if (picks.isNotEmpty) ...[
          const SizedBox(height: HmSpace.xl),
          Text('Topics in your exam', style: text.titleSmall),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [
              for (final t in picks)
                ActionChip(
                  key: Key('search-suggest-$t'),
                  label: Text(t),
                  tooltip: 'Search posts about $t',
                  onPressed: () => onPick(t),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Up to 8 topic names: the first unlit topics in study order (what the learner is about to meet), then the
/// subject names. Real syllabus names only.
List<String> suggestedTopics(StudyMapView map, {String? exclude}) {
  final out = <String>[];
  final skip = exclude?.toLowerCase();
  void add(String name) {
    final n = name.trim();
    if (n.isEmpty || out.contains(n) || n.toLowerCase() == skip) return;
    out.add(n);
  }

  for (final s in map.subjects) {
    for (final t in s.topics.where((t) => !t.lamp.lit).take(2)) {
      add(t.name);
    }
    if (out.length >= 6) break;
  }
  for (final s in map.subjects) {
    add(s.name);
  }
  return out.take(8).toList();
}
