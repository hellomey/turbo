import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hm_core/hm_core.dart';

import '../../feed/application/post_images.dart';
import 'chat_models.dart';

/// State and actions of one squad chat. The server owns order, ticks, reactions and moderation; this class polls
/// for them, shows my own messages at once, and keeps the selection of messages the long-press started.
class SquadChatController extends ChangeNotifier {
  SquadChatController({
    required this.api,
    required this.squadId,
    required this.myUserId,
    this.pollEvery = const Duration(seconds: 5),
  });

  final HmApi api;
  final String squadId;
  final String myUserId;
  final Duration pollEvery;

  List<ChatMsg> messages = const [];
  ChatMsg? pinned;
  bool loading = true;
  bool loadingOlder = false;
  bool hasOlder = false;

  /// The failure from the first load, shown with a retry. Later poll failures only set [offline].
  Object? error;
  bool offline = false;
  bool sending = false;

  /// Messages selected by long-press, in tap order.
  final Set<String> selected = {};
  ChatMsg? replyTo;

  Timer? _timer;
  bool _disposed = false;
  int _local = 0;

  static const pageSize = 50;

  bool get selecting => selected.isNotEmpty;

  List<ChatMsg> get selectedMessages => [
    for (final m in messages)
      if (selected.contains(m.id)) m,
  ];

  void start() {
    unawaited(load());
    resume();
  }

  void resume() {
    _timer?.cancel();
    _timer = Timer.periodic(pollEvery, (_) => unawaited(poll()));
  }

  void pause() => _timer?.cancel();

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    loading = messages.isEmpty;
    error = null;
    _notify();
    try {
      final page = await api.squadChat(squadId);
      _apply(page, replaceAll: true);
      offline = false;
      loading = false;
      _notify();
      unawaited(api.markSquadRead(squadId).catchError((Object _) {}));
    } on Object catch (e) {
      loading = false;
      if (messages.isEmpty) error = e;
      offline = e is HmApiException && e.isNetwork;
      _notify();
    }
  }

  /// Fetches the newest page again. Old messages can change (ticks, reactions, deletes), so it is not "after".
  Future<void> poll() async {
    if (loading || _disposed) return;
    try {
      final page = await api.squadChat(squadId);
      final before = messages.length;
      _apply(page);
      offline = false;
      _notify();
      if (messages.length != before) {
        unawaited(api.markSquadRead(squadId).catchError((Object _) {}));
      }
    } on Object catch (e) {
      if (!offline) {
        offline = e is HmApiException && e.isNetwork;
        _notify();
      }
    }
  }

  Future<void> loadOlder() async {
    if (loadingOlder || !hasOlder || messages.isEmpty) return;
    loadingOlder = true;
    _notify();
    try {
      final first = messages.firstWhere((m) => !m.pending);
      final page = await api.squadChat(
        squadId,
        before: first.createdAt.toUtc().toIso8601String(),
      );
      final rows = _items(page);
      hasOlder = rows.length >= pageSize;
      final known = {for (final m in messages) m.id};
      messages = [...rows.where((r) => !known.contains(r.id)), ...messages];
    } on Object {
      // The button stays; the learner can tap again.
    } finally {
      loadingOlder = false;
      _notify();
    }
  }

  List<ChatMsg> _items(Map<String, dynamic> page) => [
    for (final i in (page['items'] as List? ?? const []))
      if (i is Map) ChatMsg.fromJson(i.cast<String, dynamic>()),
  ];

  void _apply(Map<String, dynamic> page, {bool replaceAll = false}) {
    final fresh = _items(page);
    final p = page['pinned'];
    pinned = p is Map ? ChatMsg.fromJson(p.cast<String, dynamic>()) : null;
    if (replaceAll) hasOlder = fresh.length >= pageSize;
    final pending = messages.where((m) => m.pending).toList();
    final freshIds = {for (final m in fresh) m.id};
    // Keep older pages the learner scrolled to; the newest page comes from the server.
    final oldest = fresh.isEmpty ? null : fresh.first.createdAt;
    final older = replaceAll || oldest == null
        ? const <ChatMsg>[]
        : messages.where(
            (m) =>
                !m.pending &&
                !freshIds.contains(m.id) &&
                m.createdAt.isBefore(oldest),
          );
    messages = [...older, ...fresh, ...pending];
    selected.removeWhere((id) => !messages.any((m) => m.id == id));
  }

  // ----------------------------------------------------------- sending

  /// Sends text. [onFailed] gets the text back when it could not be sent, so the input can keep it.
  Future<void> sendText(
    String text, {
    required void Function(Object error, String text) onFailed,
  }) async {
    final body = text.trim();
    if (body.isEmpty) return;
    final reply = replyTo;
    final localId = 'local-${_local++}';
    messages = [
      ...messages,
      ChatMsg.pendingText(
        localId: localId,
        body: body,
        replyTo: reply == null
            ? null
            : ChatQuote(
                id: reply.id,
                displayName: reply.displayName,
                snippet: reply.preview,
                kind: reply.kind,
              ),
        userId: myUserId,
      ),
    ];
    replyTo = null;
    _notify();
    try {
      final sent = ChatMsg.fromJson(
        await api.postSquadChat(squadId, body: body, replyToId: reply?.id),
      );
      messages = [
        for (final m in messages)
          if (m.id == localId) sent else m,
      ];
      _notify();
    } on Object catch (e) {
      messages = [
        for (final m in messages)
          if (m.id != localId) m,
      ];
      _notify();
      onFailed(e, body);
    }
  }

  /// Compresses a photo on the phone, uploads it straight to private storage and sends it with a caption.
  Future<void> sendPhoto(PickedPhoto photo, {String caption = ''}) async {
    if (sending) return;
    sending = true;
    _notify();
    try {
      final prepared = await preparePhoto(photo.bytes);
      final ticket = await api.createChatImageUpload(
        squadId,
        prepared.contentType,
      );
      await api.putSignedUpload(
        '${ticket['uploadUrl']}',
        prepared.bytes,
        prepared.contentType,
      );
      final reply = replyTo;
      final sent = ChatMsg.fromJson(
        await api.postSquadChat(
          squadId,
          body: caption.trim(),
          replyToId: reply?.id,
          imageId: '${ticket['imageId']}',
        ),
      );
      replyTo = null;
      messages = [...messages, sent];
    } finally {
      sending = false;
      _notify();
    }
  }

  // ----------------------------------------------------------- selection

  void toggleSelect(String id) {
    if (!selected.remove(id)) selected.add(id);
    HapticFeedback.selectionClick();
    _notify();
  }

  void clearSelection() {
    if (selected.isEmpty) return;
    selected.clear();
    _notify();
  }

  void setReply(ChatMsg? m) {
    replyTo = m;
    selected.clear();
    _notify();
  }

  // ----------------------------------------------------------- actions

  ChatMsg? byId(String id) {
    for (final m in messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  void _replace(String id, ChatMsg Function(ChatMsg) f) {
    messages = [
      for (final m in messages)
        if (m.id == id) f(m) else m,
    ];
    if (pinned?.id == id) pinned = f(pinned!);
  }

  /// Choosing the emoji I already chose takes it back. The bubble updates at once; the server decides.
  Future<void> react(String id, String emoji) async {
    final m = byId(id);
    if (m == null) return;
    final before = m.reactions;
    final mineNow = before.where((r) => r.mine).map((r) => r.emoji).firstOrNull;
    final next = <ChatReactionCount>[];
    for (final r in before) {
      final isMine = r.mine;
      final count = isMine ? r.count - 1 : r.count;
      if (count > 0) {
        next.add(ChatReactionCount(emoji: r.emoji, count: count, mine: false));
      }
    }
    if (mineNow != emoji) {
      final i = next.indexWhere((r) => r.emoji == emoji);
      if (i >= 0) {
        next[i] = ChatReactionCount(
          emoji: emoji,
          count: next[i].count + 1,
          mine: true,
        );
      } else {
        next.add(ChatReactionCount(emoji: emoji, count: 1, mine: true));
      }
    }
    _replace(id, (x) => x.copyWith(reactions: next));
    selected.clear();
    _notify();
    try {
      await api.reactToSquadMessage(id, emoji);
    } on Object {
      _replace(id, (x) => x.copyWith(reactions: before));
      _notify();
      rethrow;
    }
  }

  Future<void> star(List<ChatMsg> targets) async {
    // If every selected message is starred this unstars them, like WhatsApp.
    final on = !targets.every((m) => m.starred);
    for (final m in targets) {
      _replace(m.id, (x) => x.copyWith(starred: on));
    }
    selected.clear();
    _notify();
    try {
      for (final m in targets) {
        await api.starSquadMessage(m.id, on);
      }
    } on Object {
      for (final m in targets) {
        _replace(m.id, (x) => x.copyWith(starred: !on));
      }
      _notify();
      rethrow;
    }
  }

  Future<void> delete(List<ChatMsg> targets, String scope) async {
    selected.clear();
    _notify();
    for (final m in targets) {
      await api.deleteSquadMessage(m.id, scope);
    }
    await poll();
    if (scope == 'me') {
      final gone = {for (final m in targets) m.id};
      messages = [
        for (final m in messages)
          if (!gone.contains(m.id)) m,
      ];
      _notify();
    }
  }

  Future<void> pin(String? messageId) async {
    selected.clear();
    _notify();
    await api.pinSquadMessage(squadId, messageId);
    await poll();
  }
}
