import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../feed/domain/feed_models.dart' show PersonView;
import '../application/direct_providers.dart';
import '../domain/direct_models.dart';
import 'direct_thread_screen.dart';

/// Opens (or starts) the chat with [person] and shows it. A person who does not follow back and does not take
/// messages from anyone gets a calm line instead of a dead end. Returns when the thread is closed.
Future<void> startDirectChat(
  BuildContext context,
  WidgetRef ref,
  PersonView person, {
  bool replace = false,
}) async {
  final toast = HmToast.of(context);
  final nav = Navigator.of(context);
  try {
    final chat = DirectChatSummaryView.fromJson(
      await ref.read(hmApiProvider).openDirectChat(person.id),
    );
    final route = MaterialPageRoute<void>(
      builder: (_) =>
          DirectThreadScreen(chatId: chat.chatId, person: chat.person),
    );
    if (replace) {
      await nav.pushReplacement(route);
    } else {
      await nav.push(route);
    }
  } on Object catch (e) {
    final notAllowed = e is HmApiException && e.code == 'DM_NOT_ALLOWED';
    toast.show(
      notAllowed
          ? 'You can message ${person.name} once you follow each other, or if they allow messages from anyone.'
          : messageOf(e),
      kind: notAllowed ? HmToastKind.warning : HmToastKind.error,
    );
  }
}

/// New message: people I followed most recently first, and a search for anyone else. Real people only.
class NewMessageScreen extends ConsumerStatefulWidget {
  const NewMessageScreen({super.key});

  @override
  ConsumerState<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends ConsumerState<NewMessageScreen> {
  final _q = TextEditingController();
  Timer? _debounce;
  List<PersonView> _found = const [];
  String _searched = '';
  bool _busy = false;
  Object? _error;
  int _seq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _changed(String v) {
    _debounce?.cancel();
    final term = v.trim();
    if (term.length < 2) {
      setState(() {
        _found = const [];
        _searched = '';
        _error = null;
        _busy = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _run(term));
  }

  Future<void> _run(String term) async {
    final mine = ++_seq;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await ref.read(hmApiProvider).search(term, type: 'people');
      if (!mounted || mine != _seq) return;
      setState(() {
        _found = [
          for (final p in (r['people'] as List? ?? const []))
            if (p is Map) PersonView.fromJson(Map<String, dynamic>.from(p)),
        ];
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
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final searching = _q.text.trim().length >= 2;
    final recent = ref.watch(recentlyFollowedProvider);
    return HmScreen(
      title: 'New message',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.sm,
              HmSpace.lg,
              HmSpace.sm,
            ),
            child: TextField(
              key: const Key('new-message-search'),
              controller: _q,
              onChanged: _changed,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search people',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          if (_busy) const LinearProgressIndicator(semanticsLabel: 'Searching'),
          Expanded(
            child: searching
                ? _results(text, p)
                : recent.when(
                    loading: () =>
                        const HmSkeletonList(label: 'Loading people'),
                    error: (e, _) => HmErrorView(
                      message: messageOf(e),
                      onRetry: () => ref.invalidate(recentlyFollowedProvider),
                    ),
                    data: (people) => people.isEmpty
                        ? const HmEmptyView(
                            title: 'Nobody to suggest yet',
                            message:
                                'Follow a few learners and they will show up here. Or search for someone by name.',
                          )
                        : _list(
                            people,
                            header: 'Recently followed',
                            text: text,
                            p: p,
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _results(TextTheme text, HmPalette p) {
    if (_error != null && _found.isEmpty) {
      return HmErrorView(
        message: messageOf(_error!),
        onRetry: () => _run(_q.text.trim()),
      );
    }
    if (_found.isEmpty && !_busy && _searched.isNotEmpty) {
      return const HmEmptyView(
        title: 'No one found',
        message: 'Try another spelling.',
      );
    }
    return _list(_found, header: null, text: text, p: p);
  }

  Widget _list(
    List<PersonView> people, {
    required String? header,
    required TextTheme text,
    required HmPalette p,
  }) {
    return ListView(
      key: const Key('new-message-list'),
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.sm,
              HmSpace.lg,
              HmSpace.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(header, style: text.titleSmall),
            ),
          ),
        for (final person in people)
          ListTile(
            key: Key('new-message-${person.id}'),
            leading: HmAvatar(
              avatarKey: person.avatarKey,
              name: person.name,
              size: 44,
              ring: false,
            ),
            title: Text(
              person.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(
              Icons.chat_bubble_outline_rounded,
              color: p.textMuted,
            ),
            onTap: () => startDirectChat(context, ref, person, replace: true),
          ),
      ],
    );
  }
}
