import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import '../../social/domain/social_models.dart' show FollowKind;
import '../../social/presentation/follow_counts.dart';
import 'post_card.dart';

/// The endless list for one tab, as slivers so it scrolls together with the Today header.
class FeedSliver extends ConsumerWidget {
  const FeedSliver({super.key, required this.tab, this.onWrite});

  final FeedTab tab;
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(feedControllerProvider(tab));
    final ctrl = ref.read(feedControllerProvider(tab).notifier);
    if (s.items.isEmpty) {
      if (s.loading) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(HmSpace.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      if (s.error != null) {
        return SliverToBoxAdapter(
          child: HmErrorView(
            message: messageOf(s.error!),
            onRetry: ctrl.refresh,
          ),
        );
      }
      return SliverToBoxAdapter(
        child: HmEmptyView(
          art: null,
          title: tab == FeedTab.mates
              ? 'Your mates are quiet'
              : 'Be the first to post',
          message: tab == FeedTab.mates
              ? 'Follow learners preparing for your exam, and their posts show here.'
              : 'Share a doubt, a tip or what you studied today.',
          actionLabel: onWrite == null ? null : 'Write a post',
          onAction: onWrite,
        ),
      );
    }
    return SliverList.builder(
      itemCount: s.items.length + 1,
      itemBuilder: (context, i) {
        if (i == s.items.length) {
          if (!s.done) {
            // Reaching the end asks for the next page.
            Future.microtask(ctrl.loadMore);
            return const Padding(
              padding: EdgeInsets.all(HmSpace.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return const Padding(
            padding: EdgeInsets.all(HmSpace.lg),
            child: Center(child: Text("You're all caught up.")),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            0,
            HmSpace.lg,
            HmSpace.md,
          ),
          child: PostCard(post: s.items[i]),
        );
      },
    );
  }
}

/// One post with its comments.
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen> {
  final _reply = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref.read(hmApiProvider).addComment(widget.postId, body);
      _reply.clear();
      ref
        ..invalidate(commentsProvider(widget.postId))
        ..invalidate(postProvider(widget.postId));
    } on Object catch (e) {
      if (mounted) {
        HmToast.of(context).failure(e);
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postProvider(widget.postId));
    final comments = ref.watch(commentsProvider(widget.postId));
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Post',
      body: post.when(
        loading: () => const HmSkeletonList(label: 'Loading post'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(postProvider(widget.postId)),
        ),
        data: (p) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  PostCard(post: p, openable: false),
                  const SizedBox(height: HmSpace.lg),
                  Text('Comments', style: text.titleMedium),
                  const SizedBox(height: HmSpace.sm),
                  ...comments.when(
                    loading: () => [const LinearProgressIndicator()],
                    error: (e, _) => [Text(messageOf(e))],
                    data: (list) => list.isEmpty
                        ? [
                            Padding(
                              padding: const EdgeInsets.all(HmSpace.lg),
                              child: Column(
                                children: [
                                  const HmMey(HmPic.meyThink, size: 90),
                                  const SizedBox(height: HmSpace.sm),
                                  Text(
                                    p.kind == 'doubt'
                                        ? 'No answers yet. Know it? Help a mate.'
                                        : 'No comments yet.',
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ]
                        : [
                            for (final c in list)
                              _CommentTile(comment: c, postId: p.id),
                          ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  HmSpace.md,
                  HmSpace.xs,
                  HmSpace.md,
                  HmSpace.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('comment-input'),
                        controller: _reply,
                        maxLength: 600,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Write a comment',
                          counterText: '',
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('comment-send'),
                      tooltip: 'Send',
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends ConsumerWidget {
  const _CommentTile({required this.comment, required this.postId});

  final CommentView comment;
  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: HmAvatar(
        id: comment.author.avatarId,
        seed: comment.author.avatarSeed,
        style: comment.author.avatarStyle,
        name: comment.author.name,
        size: 36,
        ring: false,
      ),
      title: Text(
        '${comment.author.name} · ${ago(comment.createdAt, DateTime.now())}',
        style: text.labelLarge,
      ),
      subtitle: Text(
        comment.body,
        style: text.bodyMedium?.copyWith(color: p.text),
      ),
      trailing: IconButton(
        tooltip: comment.isMine ? 'Delete comment' : 'Report comment',
        icon: Icon(
          comment.isMine ? Icons.delete_outline_rounded : Icons.flag_outlined,
          size: 20,
        ),
        onPressed: () async {
          String? msg;
          if (comment.isMine) {
            try {
              await ref.read(hmApiProvider).deleteComment(comment.id);
              ref
                ..invalidate(commentsProvider(postId))
                ..invalidate(postProvider(postId));
              msg = 'Comment deleted.';
            } on Object catch (e) {
              msg = messageOf(e);
            }
          } else {
            final reason = await pickReportReason(context);
            if (reason == null) return;
            msg = await ref
                .read(postActionsProvider)
                .report('post_comment', comment.id, reason);
          }
          if (msg != null && context.mounted) {
            HmToast.of(context).show(msg);
          }
        },
      ),
    );
  }
}

/// A learner's public profile: avatar, exam, counts, Follow, recent posts.
class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(publicProfileProvider(userId));
    final text = Theme.of(context).textTheme;
    return HmScreen(
      body: profile.when(
        loading: () => const HmSkeletonList(label: 'Loading profile'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(publicProfileProvider(userId)),
        ),
        data: (pr) => ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            Center(
              child: HmAvatar(
                id: pr.person.avatarId,
                seed: pr.person.avatarSeed,
                style: pr.person.avatarStyle,
                name: pr.person.name,
                size: 104,
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Text(
              pr.person.name,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            if (pr.trackCode != null)
              Text(
                'Preparing for ${trackName(pr.trackCode)}',
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            const SizedBox(height: HmSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Count(label: 'Posts', value: pr.posts),
                FollowCounts(
                  followers: pr.followers,
                  following: pr.following,
                  onOpenFollowers: () => openFollowList(
                    context,
                    userId: userId,
                    kind: FollowKind.followers,
                    ownerName: pr.isMe ? null : pr.person.name,
                  ),
                  onOpenFollowing: () => openFollowList(
                    context,
                    userId: userId,
                    kind: FollowKind.following,
                    ownerName: pr.isMe ? null : pr.person.name,
                  ),
                ),
              ],
            ),
            const SizedBox(height: HmSpace.md),
            if (!pr.isMe)
              Center(
                child: HmChunkyButton(
                  key: const Key('profile-follow'),
                  label: pr.followedByMe ? 'Following' : 'Follow',
                  icon: pr.followedByMe
                      ? Icons.check_rounded
                      : Icons.person_add_alt_rounded,
                  expand: false,
                  tone: pr.followedByMe
                      ? HmButtonTone.secondary
                      : HmButtonTone.primary,
                  onPressed: () async {
                    try {
                      await ref
                          .read(hmApiProvider)
                          .follow(userId, !pr.followedByMe);
                      ref
                        ..invalidate(publicProfileProvider(userId))
                        ..invalidate(feedControllerProvider(FeedTab.mates));
                    } on Object catch (e) {
                      if (context.mounted) {
                        HmToast.of(context).failure(e);
                      }
                    }
                  },
                ),
              ),
            const SizedBox(height: HmSpace.lg),
            if (pr.recentPosts.isEmpty)
              const HmEmptyView(title: 'No posts yet')
            else
              for (final p in pr.recentPosts)
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.md),
                  child: PostCard(post: p),
                ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
      child: Column(
        children: [
          Text(
            '$value',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(label, style: text.bodySmall),
        ],
      ),
    );
  }
}

class SavedPostsScreen extends ConsumerWidget {
  const SavedPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedPostsProvider);
    return HmScreen(
      title: 'Saved posts',
      body: saved.when(
        loading: () => const HmSkeletonList(label: 'Loading saved posts'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(savedPostsProvider),
        ),
        data: (list) => list.isEmpty
            ? const HmEmptyView(
                title: 'Nothing saved yet',
                message: 'Tap the bookmark on a post to keep it here.',
              )
            : ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  for (final p in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: HmSpace.md),
                      child: PostCard(post: p),
                    ),
                ],
              ),
      ),
    );
  }
}
