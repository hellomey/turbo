import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/feed_controller.dart';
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

  Widget? _state(bool short, bool empty, String what) {
    if (short) {
      return HmEmptyView(
        title: what == 'people' ? 'Find your mates' : 'Find posts',
        message: what == 'people'
            ? 'Type at least 2 letters of a display name.'
            : 'Type at least 2 letters: a topic, a word, or an exam like "group 4".',
      );
    }
    if (_error != null && empty) {
      return HmErrorView(
        message: messageOf(_error!),
        onRetry: () => _run(_q.text.trim()),
      );
    }
    if (empty && !_busy && _searched.isNotEmpty) {
      return HmEmptyView(
        title: what == 'people' ? 'No one found' : 'No posts found',
        message: what == 'people'
            ? 'Try another spelling.'
            : 'Try a shorter word or another topic.',
      );
    }
    return null;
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
              id: p.avatarId,
              seed: p.avatarSeed,
              style: p.avatarStyle,
              name: p.name,
              size: 40,
              ring: false,
            ),
            title: Text(p.name),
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
