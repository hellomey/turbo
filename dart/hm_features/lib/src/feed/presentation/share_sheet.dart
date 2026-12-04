import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/share_to_chat.dart';

/// The link that opens a shared object for someone who has no account yet.
String shareLinkFor(ShareObject o) =>
    'https://heymey.app/try?src=share&${o.kind}=${Uri.encodeQueryComponent(o.id)}';

/// Instagram-style share sheet: squads and mates to send to, and "Share via" for the system share sheet. Works for
/// posts, doubts and any other [ShareObject].
Future<void> showShareSheet(BuildContext context, ShareObject object) =>
    showHmSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ShareSheet(object: object),
    );

class ShareSheet extends ConsumerStatefulWidget {
  const ShareSheet({super.key, required this.object});

  final ShareObject object;

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  final _sent = <String>{};
  final _busy = <String>{};

  Future<void> _send(ShareTarget t) async {
    if (_busy.contains(t.id) || _sent.contains(t.id)) return;
    setState(() => _busy.add(t.id));
    final toast = HmToast.of(context);
    try {
      await ref.read(shareToChatRepositoryProvider).send(t, widget.object);
      if (mounted) setState(() => _sent.add(t.id));
    } on Object catch (e) {
      toast.show(
        e is UnsupportedError
            ? 'Sending to chats is not available yet. Use Share via for now.'
            : messageOf(e),
        kind: HmToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy.remove(t.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final targets = ref.watch(shareTargetsProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Send to',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Flexible(
            child: targets.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(HmSpace.xl),
                child: HmSpinner(label: 'Loading your chats'),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(HmSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Your chats did not load.',
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                    TextButton(
                      key: const Key('share-retry'),
                      onPressed: () => ref.invalidate(shareTargetsProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(HmSpace.lg),
                      child: Text(
                        'No chats to send to yet. Share via works with any app.',
                        key: const Key('share-empty'),
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final t in list)
                          ListTile(
                            key: Key('share-target-${t.id}'),
                            leading: t.isSquad
                                ? const Icon(Icons.groups_rounded)
                                : HmAvatar(
                                    avatarKey: t.avatarKey,
                                    name: t.name,
                                    size: 36,
                                    ring: false,
                                  ),
                            title: Text(
                              t.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: _sent.contains(t.id)
                                ? const Icon(Icons.check_rounded)
                                : OutlinedButton(
                                    onPressed: _busy.contains(t.id)
                                        ? null
                                        : () => _send(t),
                                    child: const Text('Send'),
                                  ),
                          ),
                      ],
                    ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            key: const Key('share-via'),
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Share via'),
            onTap: () {
              ref
                  .read(shareServiceProvider)
                  .shareText(
                    '${widget.object.title} ${shareLinkFor(widget.object)}',
                  );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
