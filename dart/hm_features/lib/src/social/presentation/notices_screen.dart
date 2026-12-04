import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/ports.dart' show messageOf;
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/domain/feed_models.dart' show ago;
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../application/notices_controller.dart';
import '../domain/social_models.dart';
import 'follow_requests_screen.dart';

/// The in-app inbox (r22): who followed you. Opening it marks everything read; unread rows keep a dot for this
/// visit. Tapping a row opens that person's profile.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  var _marked = false;

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(noticesProvider);
    // Mark read once the list has loaded, so the dots show for this visit and the badge clears.
    if (!_marked && inbox.hasValue && (inbox.value?.unread ?? 0) > 0) {
      _marked = true;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) ref.read(noticesProvider.notifier).markAllRead();
      });
    }
    return HmScreen(
      title: 'Activity',
      onRefresh: () async => ref.refresh(noticesProvider.future),
      body: inbox.when(
        loading: () => const HmSkeletonList(label: 'Loading activity'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(noticesProvider),
        ),
        data: (s) => NoticesBody(
          items: s.items,
          hasMore: s.hasMore,
          loadingMore: s.loadingMore,
          onLoadMore: () => ref.read(noticesProvider.notifier).loadMore(),
          onOpen: (n) => openNotice(context, n),
        ),
      ),
    );
  }
}

/// Where a tap on an activity row goes: the requests screen for a follow request, otherwise the person's profile.
void openNotice(BuildContext context, NoticeView n) {
  if (n.kind == 'follow_request') {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FollowRequestsScreen()),
    );
    return;
  }
  final actor = n.actorId;
  if (actor == null) return;
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PublicProfileScreen(userId: actor)),
  );
}

/// Layout only, for tests and goldens.
class NoticesBody extends StatelessWidget {
  const NoticesBody({
    super.key,
    required this.items,
    required this.onOpen,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
    this.now,
  });

  final List<NoticeView> items;
  final void Function(NoticeView notice) onOpen;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const HmEmptyView(
        title: 'Nothing new',
        message:
            'When someone follows you, you will see it here. Posts that help other learners are the best way to be found.',
      );
    }
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final clock = now ?? DateTime.now();
    return ListView.separated(
      key: const Key('notices-list'),
      padding: const EdgeInsets.fromLTRB(
        HmSpace.md,
        HmSpace.sm,
        HmSpace.md,
        HmSpace.xl,
      ),
      itemCount: items.length + (hasMore ? 1 : 0),
      separatorBuilder: (_, _) => Divider(height: 1, color: p.outline),
      itemBuilder: (context, i) {
        if (i == items.length) {
          return Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: Center(
              child: HmSecondaryButton(
                key: const Key('notices-more'),
                label: loadingMore ? 'Loading…' : 'Show older',
                onPressed: loadingMore ? null : onLoadMore,
              ),
            ),
          );
        }
        final n = items[i];
        return Semantics(
          container: true,
          label: '${n.body}${n.read ? '' : ' New.'}',
          child: InkWell(
            key: Key('notice-${n.id}'),
            onTap: n.actorId == null ? null : () => onOpen(n),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: HmSpace.md),
              child: Row(
                children: [
                  Icon(
                    n.kind == 'follow_request'
                        ? Icons.how_to_reg_outlined
                        : Icons.person_add_alt_1_rounded,
                    color: p.primaryText,
                  ),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.body,
                          style: text.bodyLarge?.copyWith(
                            fontWeight: n.read
                                ? FontWeight.w500
                                : FontWeight.w800,
                          ),
                        ),
                        Text(
                          ago(n.createdAt, clock),
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (!n.read)
                    Container(
                      key: Key('notice-dot-${n.id}'),
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(left: HmSpace.sm),
                      decoration: BoxDecoration(
                        color: p.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
