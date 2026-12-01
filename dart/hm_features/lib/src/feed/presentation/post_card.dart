import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import 'feed_screens.dart';

const _kindLabel = {
  'doubt': ('Doubt', Icons.help_outline_rounded),
  'question': ('Question to solve', Icons.quiz_outlined),
  'study_log': ('Study log', Icons.timer_outlined),
  'milestone': ('Milestone', Icons.emoji_events_outlined),
  'mock_score': ('Mock score', Icons.fact_check_outlined),
};

/// One post: author, kind, text, and Like · Comment · Repost · Save · Share. A repost shows the original inside.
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
    return HmCard(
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
          Text(t.body, style: text.bodyLarge),
          const SizedBox(height: HmSpace.sm),
          Row(
            children: [
              _Action(
                key: Key('like-${post.id}'),
                icon: t.likedByMe
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: t.likedByMe ? p.flame : null,
                count: t.likeCount,
                label: t.likedByMe ? 'Unlike' : 'Like',
                onTap: () {
                  HapticFeedback.selectionClick();
                  actions.like(post);
                },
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
                label: 'Repost',
                onTap: () async {
                  final msg = await actions.repost(post);
                  if (msg != null && context.mounted) _snack(context, msg);
                },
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
                tooltip: 'Share',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => ref
                    .read(shareServiceProvider)
                    .shareText(
                      '${t.author.name} on HeyMey: "${t.body.length > 200 ? '${t.body.substring(0, 200)}…' : t.body}" '
                      'Study with your mates: https://heymey.app/try?src=share',
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _snack(BuildContext context, String msg) => HmToast.of(context).show(msg);

Future<void> _menu(BuildContext context, WidgetRef ref, PostView post) async {
  final actions = ref.read(postActionsProvider);
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
Future<String?> pickReportReason(BuildContext context) =>
    showModalBottomSheet<String>(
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
            id: post.author.avatarId,
            seed: post.author.avatarSeed,
            style: post.author.avatarStyle,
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
    super.key,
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
