import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something a learner can send into a chat: a post, a doubt or any other shareable object.
@immutable
class ShareObject {
  const ShareObject({
    required this.kind,
    required this.id,
    required this.title,
  });

  /// `post`, `doubt`, and so on.
  final String kind;
  final String id;

  /// A short line for the preview in the sheet (never the private body of anything).
  final String title;
}

@immutable
class ShareTarget {
  const ShareTarget({
    required this.id,
    required this.name,
    required this.isSquad,
    this.avatarKey,
  });

  final String id;
  final String name;
  final bool isSquad;
  final String? avatarKey;
}

/// What the share sheet needs from chat. The chat module (POST /v1/chats/share, docs/r30/chat.md) will provide the real
/// implementation; the sheet only knows this interface.
abstract interface class ShareToChatRepository {
  /// Squads and mates the learner can send to, most recent first.
  Future<List<ShareTarget>> targets();

  Future<void> send(ShareTarget target, ShareObject object, {String? note});
}

/// TODO(r30-chat): replace with the adapter over POST /v1/chats/share once feat/r30-chat is merged. Until then the
/// sheet shows a calm "no chats yet" state and "Share via" still works.
class PendingChatShareRepository implements ShareToChatRepository {
  const PendingChatShareRepository();

  @override
  Future<List<ShareTarget>> targets() async => const [];

  @override
  Future<void> send(
    ShareTarget target,
    ShareObject object, {
    String? note,
  }) async => throw UnsupportedError('chat share is not connected yet');
}

final shareToChatRepositoryProvider = Provider<ShareToChatRepository>(
  (ref) => const PendingChatShareRepository(),
);

final shareTargetsProvider = FutureProvider.autoDispose<List<ShareTarget>>(
  (ref) => ref.watch(shareToChatRepositoryProvider).targets(),
);
