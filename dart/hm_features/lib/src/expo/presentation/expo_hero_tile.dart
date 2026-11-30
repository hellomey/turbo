import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/expo_controller.dart';

/// The Today tile for the Expo Challenge (BOLT-0111, design/ui/22): the stall picture, the title and a Start pill.
class ExpoHeroTile extends StatelessWidget {
  const ExpoHeroTile({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Expo Challenge: 10 questions. Start the challenge',
      child: ExcludeSemantics(
        child: HmCard(
          key: const Key('today-expo-hero'),
          color: HmTint.mint,
          onTap: onOpen,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(HmRadius.md),
                child: const HmPicture(
                  HmPic.expoStall,
                  width: 104,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expo Challenge: 10 questions',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      'Finish to get your sticker code.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: HmSpace.sm),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Start the challenge',
                          style: text.labelLarge?.copyWith(
                            color: context.hm.primaryText,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: HmSpace.xs),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: context.hm.primaryText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's Expo slot. Before the challenge: the Start tile. After it (a sticker code exists): the challenge is
/// never offered again; the slot invites friends instead.
class ExpoEntryTile extends ConsumerWidget {
  const ExpoEntryTile({super.key, required this.onOpen, this.onInvite});

  final VoidCallback onOpen;

  /// Opens the Invite screen (plan v2 Phase 4). Without it the tile shares a plain link.
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(stickerCodeProvider).value?.code != null;
    if (!done) return ExpoHeroTile(onOpen: onOpen);
    return InviteFriendsTile(
      onShare:
          onInvite ??
          () => ref
              .read(shareServiceProvider)
              .shareText(
                'I am preparing for my exam on HeyMey: study map, daily practice '
                'and mock tests. Try it free: https://heymey.app/try?src=invite',
              ),
    );
  }
}

/// Shown once the Expo Challenge is done: Mey with a share button.
class InviteFriendsTile extends StatelessWidget {
  const InviteFriendsTile({super.key, required this.onShare});

  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmCard(
      key: const Key('today-invite'),
      color: HmTint.sky,
      onTap: onShare,
      child: Row(
        children: [
          const HmMey(HmPic.meySquad, size: 84),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expo Challenge done',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'Studying is easier with mates. Invite friends who are '
                  'preparing too.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: HmSpace.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 18,
                      color: context.hm.primaryText,
                    ),
                    const SizedBox(width: HmSpace.xs),
                    Text(
                      'Invite friends',
                      style: text.labelLarge?.copyWith(
                        color: context.hm.primaryText,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
