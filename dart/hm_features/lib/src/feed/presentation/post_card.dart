import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import 'feed_screens.dart';
import 'post_media.dart';
import '../application/share_to_chat.dart';
import 'share_sheet.dart';
import 'reaction_picker.dart';

const _kindLabel = {
  'doubt': ('Doubt', Icons.help_outline_rounded),
  'question': ('Question to solve', Icons.quiz_outlined),
  'study_log': ('Study log', Icons.timer_outlined),
  'milestone': ('Milestone', Icons.emoji_events_outlined),
  'mock_score': ('Mock score', Icons.fact_check_outlined),
};

/// One post: author, kind, text, photos, and React · Comment · Repost · Save · Share. A repost shows the original
/// inside. My own posts also show how many learners saw them (only to me). A post that stays on screen for a
/// second counts as seen.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post, this.openable = true});

  final PostView post;

  /// False on the post's own page.
  final bool openable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final t = post.target;
    final actions = ref.read(postActionsProvider);
    void open() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PostScreen(postId: t.id)));
    void say(String? msg) {
      if (msg != null && context.mounted) _snack(context, msg);
    }

    return SeenOnScreen(
      onSeen: () => ref.read(postViewReporterProvider).seen(t),
      child: HmCard(
        key: Key('post-${post.id}'),
        onTap: openable ? open : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.repostOf != null)
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Row(
                  children: [
                    Icon(Icons.repeat_rounded, size: 16, color: p.textMuted),
                    const SizedBox(width: HmSpace.xs),
                    Text(
                      '${post.isMine ? 'You' : post.author.name} reposted',
                      style: text.labelMedium?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
            _Header(post: t, onMenu: () => _menu(context, ref, post)),
            const SizedBox(height: HmSpace.sm),
            if (_kindLabel[t.kind] case (final label, final icon))
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.xs),
                child: HmTag(label: label, icon: icon, dense: true),
              ),
            if (t.body.isNotEmpty) Text(t.body, style: text.bodyLarge),
            if (t.images.isNotEmpty) ...[
              if (t.body.isNotEmpty) const SizedBox(height: HmSpace.sm),
              PostImages(images: t.images),
            ],
            if (t.likeCount > 0 || t.impressions != null) ...[
              const SizedBox(height: HmSpace.sm),
              Row(
                children: [
                  ReactionSummary(post: t),
                  const Spacer(),
                  if (t.impressions case final seen?)
                    Semantics(
                      label:
                          'Seen by $seen ${seen == 1 ? 'learner' : 'learners'}. Only you can see this.',
                      excludeSemantics: true,
                      child: Tooltip(
                        message: 'Only you can see this',
                        child: Row(
                          key: Key('impressions-${t.id}'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 16,
                              color: p.textMuted,
                            ),
                            const SizedBox(width: HmSpace.xs),
                            Text(
                              'Seen by $seen',
                              style: text.bodySmall?.copyWith(
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: HmSpace.xs),
            Row(
              children: [
                ReactionButton(
                  key: Key('like-${post.id}'),
                  mine: t.myReaction,
                  total: t.likeCount,
                  onReact: (r) async => say(await actions.react(post, r)),
                ),
                _Action(
                  icon: Icons.mode_comment_outlined,
                  count: t.commentCount,
                  label: 'Comment',
                  onTap: open,
                ),
                _Action(
                  icon: Icons.repeat_rounded,
                  color: t.repostedByMe ? p.primaryText : null,
                  count: t.repostCount,
                  label: t.repostedByMe ? 'Undo repost' : 'Repost',
                  onTap: () async => say(await actions.repost(post)),
                ),
                const Spacer(),
                IconButton(
                  tooltip: t.savedByMe ? 'Remove from saved' : 'Save',
                  icon: Icon(
                    t.savedByMe
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                  onPressed: () => actions.save(post),
                ),
                IconButton(
                  key: Key('share-${post.id}'),
                  tooltip: 'Share',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => showShareSheet(context, _shareObject(t)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _snack(BuildContext context, String msg) => HmToast.of(context).show(msg);

ShareObject _shareObject(PostView t) => ShareObject(
  kind: t.kind == 'doubt' ? 'doubt' : 'post',
  id: t.id,
  title: t.body.isEmpty
      ? '${t.author.name} shared a photo on HeyMey.'
      : '${t.author.name} on HeyMey: "${t.body.length > 200 ? '${t.body.substring(0, 200)}...' : t.body}"',
);

Future<void> _menu(BuildContext context, WidgetRef ref, PostView post) async {
  final actions = ref.read(postActionsProvider);
  final choice = await showHmSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Share'),
            onTap: () => Navigator.of(sheet).pop('share'),
          ),
          ListTile(
            leading: Icon(
              post.target.savedByMe
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            title: Text(post.target.savedByMe ? 'Remove from saved' : 'Save'),
            onTap: () => Navigator.of(sheet).pop('save'),
          ),
          if (post.isMine)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete post'),
              onTap: () => Navigator.of(sheet).pop('delete'),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text('View ${post.target.author.name}'),
              onTap: () => Navigator.of(sheet).pop('profile'),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report post'),
              onTap: () => Navigator.of(sheet).pop('report'),
            ),
          ],
        ],
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  switch (choice) {
    case 'share':
      await showShareSheet(context, _shareObject(post.target));
    case 'save':
      await actions.save(post);
    case 'delete':
      final msg = await actions.delete(post);
      if (msg != null && context.mounted) _snack(context, msg);
    case 'profile':
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PublicProfileScreen(userId: post.target.author.id),
        ),
      );
    case 'report':
      final reason = await pickReportReason(context);
      if (reason == null) return;
      final msg = await actions.report('post', post.target.id, reason);
      if (msg != null && context.mounted) _snack(context, msg);
  }
}

/// The report reasons moderation understands.
Future<String?> pickReportReason(BuildContext context) => showHmSheet<String>(
  context: context,
  showDragHandle: true,
  builder: (sheet) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, label) in const [
          ('spam', 'Spam or advertising'),
          ('harassment', 'Bullying or harassment'),
          ('hate', 'Hate or abuse'),
          ('cheating', 'Leaked paper or cheating'),
          ('self_harm', 'Someone may be at risk'),
          ('other', 'Something else'),
        ])
          ListTile(
            title: Text(label),
            onTap: () => Navigator.of(sheet).pop(value),
          ),
      ],
    ),
  ),
);

class _Header extends StatelessWidget {
  const _Header({required this.post, required this.onMenu});

  final PostView post;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final track = trackName(post.trackCode);
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PublicProfileScreen(userId: post.author.id),
            ),
          ),
          child: HmAvatar(
            avatarKey: post.author.avatarKey,
            name: post.author.name,
            size: 40,
            ring: false,
          ),
        ),
        const SizedBox(width: HmSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.author.name,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  if (track.isNotEmpty) track,
                  ago(post.createdAt, DateTime.now()),
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: p.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'More',
          icon: const Icon(Icons.more_horiz_rounded),
          onPressed: onMenu,
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.count,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final int count;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label, $count',
    child: InkWell(
      borderRadius: BorderRadius.circular(HmRadius.pill),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: HmSpace.xs),
              ExcludeSemantics(child: Text(count == 0 ? '' : '$count')),
            ],
          ),
        ),
      ),
    ),
  );
}
