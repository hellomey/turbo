import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../feed/domain/feed_models.dart' show PersonView;
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../application/direct_providers.dart';
import '../domain/direct_models.dart';
import '../../squad/application/chat_models.dart';
import '../../squad/presentation/chat/message_bubble.dart' show ChatShareCard;

/// The reasons offered when reporting a message (same list as squad chat).
const reportReasons = <(String, String)>[
  ('harassment', 'Bullying or insults'),
  ('hate', 'Hate against a community'),
  ('spam', 'Spam or ads'),
  ('cheating', 'Sharing answers during a test'),
  ('self_harm', 'Someone may be at risk'),
  ('other', 'Something else'),
];

/// Asks why, then reports one message. Shared by the thread and the chat list.
Future<void> reportDirectMessageFlow(
  BuildContext context,
  WidgetRef ref,
  String messageId,
) async {
  final reason = await showHmSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Why are you reporting this?')),
            for (final r in reportReasons)
              ListTile(
                key: Key('report-${r.$1}'),
                title: Text(r.$2),
                onTap: () => Navigator.pop(c, r.$1),
              ),
          ],
        ),
      ),
    ),
  );
  if (reason == null || !context.mounted) return;
  final toast = HmToast.of(context);
  try {
    await ref.read(hmApiProvider).reportDirectMessage(messageId, reason);
    toast.success('Thanks. A moderator will look at it.');
  } on Object catch (e) {
    toast.show(messageOf(e), kind: HmToastKind.error);
  }
}

/// A one-to-one chat. Messages are encrypted on the server and disappear after the chat's timer; the screen says so
/// at the top. The list refreshes every few seconds while it is open (no sockets). Long-press a message from the
/// other person to report it.
class DirectThreadScreen extends ConsumerStatefulWidget {
  const DirectThreadScreen({
    super.key,
    required this.chatId,
    required this.person,
    this.pollEvery = const Duration(seconds: 6),
  });

  final String chatId;
  final PersonView person;
  final Duration pollEvery;

  @override
  ConsumerState<DirectThreadScreen> createState() => _DirectThreadScreenState();
}

class _DirectThreadScreenState extends ConsumerState<DirectThreadScreen> {
  final _messages = <DirectMessageItem>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;
  bool _loading = true;
  bool _sending = false;
  Object? _error;
  bool _muted = false;
  int _disappear = 604800;

  @override
  void initState() {
    super.initState();
    _input.text = ref.read(chatDraftsProvider)[widget.chatId] ?? '';
    unawaited(_load());
    _timer = Timer.periodic(widget.pollEvery, (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  HmApi get _api => ref.read(hmApiProvider);

  Future<void> _load() async {
    try {
      final t = DirectThreadView.fromJson(
        await _api.directMessages(widget.chatId),
      );
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(t.items);
        _muted = t.muted;
        _disappear = t.disappearSeconds;
        _loading = false;
        _error = null;
      });
      _toBottom();
      unawaited(_markRead());
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  Future<void> _poll() async {
    if (_loading || !mounted) return;
    final last = _messages.isEmpty
        ? null
        : _messages.last.createdAt.toUtc().toIso8601String();
    try {
      final t = DirectThreadView.fromJson(
        await _api.directMessages(widget.chatId, after: last),
      );
      if (!mounted) return;
      final known = {for (final m in _messages) m.id};
      final fresh = t.items.where((m) => !known.contains(m.id)).toList();
      if (fresh.isEmpty && t.muted == _muted) return;
      setState(() {
        _messages.addAll(fresh);
        _muted = t.muted;
        _disappear = t.disappearSeconds;
      });
      if (fresh.isNotEmpty) {
        _toBottom();
        unawaited(_markRead());
      }
    } on Object {
      // Try again on the next tick; the thread keeps what it has.
    }
  }

  Future<void> _markRead() async {
    try {
      await _api.markDirectChatRead(widget.chatId);
    } on Object {
      // The next open tries again; an unread count that is briefly too high is harmless.
    }
    if (mounted) await refreshDirectUnread(ref);
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final toast = HmToast.of(context);
    try {
      final m = DirectMessageItem.fromJson(
        await _api.sendDirectMessage(widget.chatId, body),
      );
      _input.clear();
      ref.read(chatDraftsProvider.notifier).clear(widget.chatId);
      if (mounted && !_messages.any((x) => x.id == m.id)) {
        setState(() => _messages.add(m));
      }
      _toBottom();
    } on Object catch (e) {
      // The text stays in the box so nothing typed is lost.
      toast.show(_reason(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _reason(Object e) {
    if (e is HmApiException && e.details['reason'] is String) {
      return e.details['reason'] as String;
    }
    return messageOf(e);
  }

  Future<void> _setMuted(bool on) async {
    final toast = HmToast.of(context);
    try {
      final r = await _api.updateDirectChat(widget.chatId, muted: on);
      if (mounted) setState(() => _muted = r['muted'] == true);
      ref.invalidate(directInboxProvider);
      toast.success(on ? 'Chat muted.' : 'Chat unmuted.');
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  Future<void> _pickTimer() async {
    final picked = await showHmSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Disappearing messages'),
              subtitle: Text(
                'Applies to new messages. Ones already sent keep their time.',
              ),
            ),
            for (final s in disappearChoices)
              ListTile(
                key: Key('timer-$s'),
                leading: Icon(
                  s == _disappear
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(disappearLabel(s)),
                onTap: () => Navigator.pop(c, s),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == _disappear || !mounted) return;
    final toast = HmToast.of(context);
    try {
      final r = await _api.updateDirectChat(
        widget.chatId,
        disappearSeconds: picked,
      );
      if (mounted) {
        setState(
          () => _disappear = (r['disappearSeconds'] as num?)?.toInt() ?? picked,
        );
      }
      toast.success(disappearHint(picked));
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this chat?'),
        content: const Text(
          'It is cleared for you only. ${'The other person keeps their copy.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep'),
          ),
          TextButton(
            key: const Key('delete-chat-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final nav = Navigator.of(context);
    final toast = HmToast.of(context);
    try {
      await _api.deleteDirectChat(widget.chatId);
      ref.read(chatDraftsProvider.notifier).clear(widget.chatId);
      unawaited(refreshDirectUnread(ref));
      nav.pop();
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  void _openProfile() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PublicProfileScreen(userId: widget.person.id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final shown = [
      for (final m in _messages)
        if (m.expiresAt == null || m.expiresAt!.isAfter(now)) m,
    ];
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: InkWell(
          key: const Key('thread-title'),
          borderRadius: BorderRadius.circular(HmRadius.md),
          onTap: _openProfile,
          child: Row(
            children: [
              HmAvatar(
                avatarKey: widget.person.avatarKey,
                name: widget.person.name,
                size: 36,
                ring: false,
              ),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  widget.person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            key: const Key('thread-menu'),
            tooltip: 'More',
            onSelected: (v) {
              switch (v) {
                case 'profile':
                  _openProfile();
                case 'mute':
                  unawaited(_setMuted(!_muted));
                case 'timer':
                  unawaited(_pickTimer());
                case 'delete':
                  unawaited(_delete());
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'profile',
                child: Text('View profile'),
              ),
              PopupMenuItem(
                value: 'mute',
                child: Text(_muted ? 'Unmute chat' : 'Mute chat'),
              ),
              const PopupMenuItem(
                value: 'timer',
                child: Text('Disappearing messages'),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Delete chat')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: HmContentColumn(
          child: Column(
            children: [
              _TimerBanner(seconds: _disappear, onTap: _pickTimer),
              Expanded(child: _body(shown, p, text)),
              _Composer(
                controller: _input,
                sending: _sending,
                onChanged: (v) =>
                    ref.read(chatDraftsProvider.notifier).set(widget.chatId, v),
                onSend: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(List<DirectMessageItem> shown, HmPalette p, TextTheme text) {
    if (_loading) return const HmSkeletonList(label: 'Loading messages');
    if (_error != null && _messages.isEmpty) {
      return HmErrorView(message: messageOf(_error!), onRetry: _load);
    }
    if (shown.isEmpty) {
      return HmEmptyView(
        title: 'Say hello',
        message:
            'Be kind and keep it about studying. No phone numbers, links or other apps. '
            '${disappearHint(_disappear)}',
      );
    }
    return ListView.builder(
      key: const Key('thread-list'),
      controller: _scroll,
      padding: const EdgeInsets.all(HmSpace.md),
      itemCount: shown.length,
      itemBuilder: (_, i) {
        final m = shown[i];
        return Align(
          alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
          child: GestureDetector(
            onLongPress: m.mine || m.hidden
                ? null
                : () => reportDirectMessageFlow(context, ref, m.id),
            child: Container(
              key: Key('dm-${m.id}'),
              constraints: BoxConstraints(
                maxWidth: (MediaQuery.sizeOf(context).width * 0.78).clamp(
                  0,
                  420,
                ),
              ),
              margin: const EdgeInsets.only(bottom: HmSpace.xs),
              padding: const EdgeInsets.symmetric(
                horizontal: HmSpace.md,
                vertical: HmSpace.sm,
              ),
              decoration: BoxDecoration(
                color: m.mine ? p.primary.withValues(alpha: 0.16) : p.surface,
                borderRadius: BorderRadius.circular(HmRadius.md),
                border: Border.all(color: p.outline.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (parseDirectShare(m.body) case final share?) ...[
                    ChatShareCard(share: share.card),
                    if ((share.note ?? '').isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(share.note!, style: text.bodyLarge),
                      ),
                  ] else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        m.hidden
                            ? 'Removed by a moderator'
                            : (m.body ?? 'This message cannot be shown.'),
                        style: text.bodyLarge?.copyWith(
                          fontStyle: m.hidden ? FontStyle.italic : null,
                          color: m.hidden ? p.textMuted : null,
                        ),
                      ),
                    ),
                  Text(
                    _clock(m.createdAt),
                    style: text.labelSmall?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _TimerBanner extends StatelessWidget {
  const _TimerBanner({required this.seconds, required this.onTap});

  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Disappearing messages: ${disappearLabel(seconds)}. Change.',
      child: InkWell(
        key: const Key('thread-timer'),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          color: p.surface2,
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.md,
            vertical: HmSpace.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 18, color: p.textMuted),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  'Messages are private and encrypted. ${disappearHint(seconds)}',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
              Icon(Icons.timer_outlined, size: 18, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onChanged,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(HmSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              key: const Key('chat-input'),
              controller: controller,
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              onChanged: onChanged,
              textCapitalization: TextCapitalization.sentences,
              buildCounter:
                  (
                    _, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
              decoration: const InputDecoration(hintText: 'Message'),
            ),
          ),
          const SizedBox(width: HmSpace.xs),
          IconButton.filled(
            key: const Key('chat-send'),
            tooltip: 'Send',
            onPressed: sending ? null : onSend,
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
