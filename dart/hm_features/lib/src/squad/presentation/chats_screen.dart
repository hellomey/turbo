// Chats (plan v2 §4 Social): my squad chats with the last message, its time and what I have not read.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../tracks/application/tracks_provider.dart';
import '../application/chats_provider.dart';

/// "14:05" today, "Yesterday", or "3 Dec".
String chatTime(DateTime t, DateTime now) {
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
  if (diff == 1) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${t.day} ${months[t.month - 1]}';
}

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({
    super.key,
    required this.onOpenSquad,
    required this.onFindSquads,
  });

  final ValueChanged<String> onOpenSquad;
  final VoidCallback onFindSquads;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final inbox = ref.watch(chatInboxProvider);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Chats'),
        actions: [
          IconButton(
            key: const Key('chats-find'),
            tooltip: 'Find squads',
            icon: const Icon(Icons.group_add_outlined),
            onPressed: onFindSquads,
          ),
        ],
      ),
      body: inbox.when(
        loading: () => const HmSkeletonList(label: 'Loading your chats'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(chatInboxProvider),
        ),
        data: (v) {
          if (v.items.isEmpty) {
            return HmEmptyView(
              art: HmArtName.mascotWave,
              title: 'No chats yet',
              message:
                  'Join a squad to chat with people preparing for the same exam.',
              actionLabel: 'Find squads',
              onAction: onFindSquads,
            );
          }
          final now = DateTime.now();
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(chatInboxProvider),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
              itemCount: v.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 76),
              itemBuilder: (context, i) {
                final c = v.items[i];
                final preview = !c.hasMessages
                    ? 'No messages yet. Say hello.'
                    : c.lastHidden
                    ? 'Message removed by moderation'
                    : '${c.lastMine ? 'You' : c.lastAuthor}: ${c.lastBody ?? ''}';
                final unread = c.unread > 0;
                return ListTile(
                  key: Key('chat-${c.squadId}'),
                  onTap: () => onOpenSquad(c.squadId),
                  leading: HmAvatar(name: c.name, size: 48, ring: false),
                  title: Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontWeight: unread ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: unread ? null : p.textMuted,
                          fontStyle: c.lastHidden ? FontStyle.italic : null,
                        ),
                      ),
                      Text(
                        examName(c.examCode),
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (c.lastAt != null)
                        Text(
                          chatTime(c.lastAt!, now),
                          style: text.bodySmall?.copyWith(
                            color: unread ? p.primary : p.textMuted,
                          ),
                        ),
                      const SizedBox(height: HmSpace.xs),
                      if (unread)
                        Badge(
                          key: Key('chat-unread-${c.squadId}'),
                          label: Text(c.unread > 99 ? '99+' : '${c.unread}'),
                          backgroundColor: p.primary,
                          textColor: p.onPrimary,
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
