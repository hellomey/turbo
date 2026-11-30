import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/feed_models.dart';

enum FeedTab { forYou, mates }

@immutable
class FeedState {
  const FeedState({
    this.items = const [],
    this.cursor,
    this.loading = false,
    this.done = false,
    this.error,
  });

  final List<PostView> items;
  final String? cursor;
  final bool loading;
  final bool done;
  final Object? error;

  FeedState copyWith({
    List<PostView>? items,
    String? cursor,
    bool? loading,
    bool? done,
    Object? error,
    bool clearError = false,
  }) => FeedState(
    items: items ?? this.items,
    cursor: cursor ?? this.cursor,
    loading: loading ?? this.loading,
    done: done ?? this.done,
    error: clearError ? null : (error ?? this.error),
  );
}

/// An endless list for one tab: loads the next page as the learner scrolls; actions update the card at once.
class FeedController extends Notifier<FeedState> {
  FeedController(this.tab);

  final FeedTab tab;

  @override
  FeedState build() {
    Future.microtask(loadMore);
    return const FeedState(loading: true);
  }

  HmApi get _api => ref.read(hmApiProvider);

  Future<void> refresh() async {
    state = const FeedState(loading: true);
    await _load(null);
  }

  Future<void> loadMore() async {
    if (state.done || (state.loading && state.items.isNotEmpty)) return;
    state = state.copyWith(loading: true, clearError: true);
    await _load(state.cursor);
  }

  Future<void> _load(String? cursor) async {
    try {
      final page = await _api.feed(
        tab == FeedTab.forYou ? 'for_you' : 'mates',
        cursor: cursor,
      );
      if (!ref.mounted) return;
      final items = [
        for (final p in (page['items'] as List? ?? const []))
          PostView.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      final next = page['nextCursor'] as String?;
      state = FeedState(
        items: [
          ...(cursor == null ? const <PostView>[] : state.items),
          ...items,
        ],
        cursor: next,
        done: next == null,
      );
    } on Object catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    }
  }

  /// Puts a just-written post at the top.
  void prepend(PostView p) =>
      state = state.copyWith(items: [p, ...state.items]);

  void replace(PostView p) => state = state.copyWith(
    items: [
      for (final x in state.items)
        if (x.id == p.id)
          p
        else if (x.repostOf?.id == p.id)
          PostView(
            id: x.id,
            kind: x.kind,
            body: x.body,
            author: x.author,
            createdAt: x.createdAt,
            isMine: x.isMine,
            repostOf: p,
          )
        else
          x,
    ],
  );

  void remove(String id) => state = state.copyWith(
    items: [
      for (final x in state.items)
        if (x.id != id) x,
    ],
  );
}

final feedControllerProvider =
    NotifierProvider.family<FeedController, FeedState, FeedTab>(
      FeedController.new,
    );

/// Post actions shared by every list. Optimistic: the card changes at once and settles on the server's answer.
class PostActions {
  PostActions(this.ref);
  final Ref ref;

  HmApi get _api => ref.read(hmApiProvider);

  void _everywhere(PostView p) {
    for (final t in FeedTab.values) {
      ref.read(feedControllerProvider(t).notifier).replace(p);
    }
  }

  Future<void> like(PostView post) async {
    final t = post.target;
    final on = !t.likedByMe;
    _everywhere(
      t.copyWith(likedByMe: on, likeCount: t.likeCount + (on ? 1 : -1)),
    );
    try {
      _everywhere(PostView.fromJson(await _api.likePost(t.id, on)));
    } on Object {
      _everywhere(t);
    }
  }

  Future<void> save(PostView post) async {
    final t = post.target;
    final on = !t.savedByMe;
    _everywhere(t.copyWith(savedByMe: on));
    try {
      _everywhere(PostView.fromJson(await _api.savePost(t.id, on)));
    } on Object {
      _everywhere(t);
    }
  }

  Future<String?> repost(PostView post) async {
    final t = post.target;
    if (t.repostedByMe) return 'You already reposted this.';
    try {
      final r = PostView.fromJson(await _api.repost(t.id));
      _everywhere(
        t.copyWith(repostedByMe: true, repostCount: t.repostCount + 1),
      );
      ref.read(feedControllerProvider(FeedTab.mates).notifier).prepend(r);
      return 'Reposted to your mates.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> delete(PostView post) async {
    try {
      await _api.deletePost(post.id);
      for (final t in FeedTab.values) {
        ref.read(feedControllerProvider(t).notifier).remove(post.id);
      }
      return 'Post deleted.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> report(String kind, String id, String reason) async {
    try {
      await _api.reportPost(targetKind: kind, targetId: id, reason: reason);
      return 'Thanks. A moderator will look at it.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }
}

final postActionsProvider = Provider<PostActions>(PostActions.new);

final commentsProvider = FutureProvider.autoDispose
    .family<List<CommentView>, String>((ref, postId) async {
      final page = await ref.watch(hmApiProvider).comments(postId);
      return [
        for (final c in (page['items'] as List? ?? const []))
          CommentView.fromJson(Map<String, dynamic>.from(c as Map)),
      ];
    });

final postProvider = FutureProvider.autoDispose.family<PostView, String>(
  (ref, id) async =>
      PostView.fromJson(await ref.watch(hmApiProvider).getPost(id)),
);

final publicProfileProvider = FutureProvider.autoDispose
    .family<ProfileView, String>(
      (ref, id) async => ProfileView.fromJson(
        await ref.watch(hmApiProvider).publicProfile(id),
      ),
    );

final savedPostsProvider = FutureProvider.autoDispose<List<PostView>>((
  ref,
) async {
  final page = await ref.watch(hmApiProvider).savedPosts();
  return [
    for (final p in (page['items'] as List? ?? const []))
      PostView.fromJson(Map<String, dynamic>.from(p as Map)),
  ];
});
