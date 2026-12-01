import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/ports.dart' show messageOf;
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/application/feed_controller.dart' show publicProfileProvider;
import '../domain/social_models.dart';
import 'follow_list_screen.dart';

/// Followers and following counts, each a button that opens its list (r22). Counts are the server's real numbers.
class FollowCounts extends StatelessWidget {
  const FollowCounts({
    super.key,
    required this.followers,
    required this.following,
    required this.onOpenFollowers,
    required this.onOpenFollowing,
  });

  final int followers;
  final int following;
  final VoidCallback onOpenFollowers;
  final VoidCallback onOpenFollowing;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _CountButton(
        key: const Key('count-followers'),
        value: followers,
        label: 'Followers',
        semantics: '$followers ${followers == 1 ? 'follower' : 'followers'}',
        onTap: onOpenFollowers,
      ),
      _CountButton(
        key: const Key('count-following'),
        value: following,
        label: 'Following',
        semantics: 'Following $following',
        onTap: onOpenFollowing,
      ),
    ],
  );
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    super.key,
    required this.value,
    required this.label,
    required this.semantics,
    required this.onTap,
  });

  final int value;
  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$semantics. Opens the list.',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 96, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HmSpace.lg,
              vertical: HmSpace.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$value',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(label, style: text.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens one list from anywhere.
void openFollowList(
  BuildContext context, {
  required String userId,
  required FollowKind kind,
  String? ownerName,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        FollowListScreen(userId: userId, kind: kind, ownerName: ownerName),
  ),
);

/// My own counts, for the Profile. Loads from my public profile; if that fails it says so and offers a retry instead of
/// showing zeros.
class MyFollowCounts extends ConsumerWidget {
  const MyFollowCounts({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(publicProfileProvider(userId));
    return switch (profile) {
      AsyncData(:final value) => FollowCounts(
        followers: value.followers,
        following: value.following,
        onOpenFollowers: () =>
            openFollowList(context, userId: userId, kind: FollowKind.followers),
        onOpenFollowing: () =>
            openFollowList(context, userId: userId, kind: FollowKind.following),
      ),
      AsyncError(:final error) => Center(
        child: TextButton.icon(
          key: const Key('count-retry'),
          onPressed: () => ref.invalidate(publicProfileProvider(userId)),
          icon: const Icon(Icons.refresh_rounded),
          label: Text('${messageOf(error)} Tap to retry'),
        ),
      ),
      _ => const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
    };
  }
}
