// Desk Feed (plan v2 Phase 4): the newest learner posts, read-only, for moderators. Hide goes through moderation:
// the server files a case decided as "hide", the author sees the guideline reason, and the decision is audited.
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';
import 'moderation_screens.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const feedPostKindLabels = {
  'text': 'Post',
  'doubt': 'Doubt',
  'question': 'Question',
  'study_log': 'Study log',
  'milestone': 'Milestone',
  'mock_score': 'Mock score',
};

/// The newest page of posts. Older pages are appended by the screen with the cursor.
final deskFeedProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskFeed(),
);

class DeskFeedScreen extends ConsumerStatefulWidget {
  const DeskFeedScreen({super.key});

  @override
  ConsumerState<DeskFeedScreen> createState() => _DeskFeedScreenState();
}

class _DeskFeedScreenState extends ConsumerState<DeskFeedScreen> {
  final _older = <Map<String, dynamic>>[];
  final _hiddenNow = <String>{};
  String? _cursor;
  bool _cursorSet = false;
  bool _loadingMore = false;

  List<Map<String, dynamic>> _items(Object? v) => [
    for (final i in (v as List? ?? const []))
      if (i is Map) i.cast<String, dynamic>(),
  ];

  Future<void> _refresh() async {
    setState(() {
      _older.clear();
      _hiddenNow.clear();
      _cursorSet = false;
    });
    ref.invalidate(deskFeedProvider);
  }

  Future<void> _more() async {
    final cursor = _cursor;
    if (cursor == null) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref.read(hmApiProvider).deskFeed(cursor: cursor);
      if (!mounted) return;
      setState(() {
        _older.addAll(_items(page['items']));
        _cursor = page['nextCursor'] as String?;
        _cursorSet = true;
      });
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_err(e))));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _hide(Map<String, dynamic> post, List<String> guidelines) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ModReasonDialog(action: 'hide', guidelines: guidelines),
    );
    if (reason == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .deskFeedHide(
            targetKind: 'post',
            targetId: '${post['id']}',
            reasonShown: reason,
          );
      setState(() => _hiddenNow.add('${post['id']}'));
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Hidden. Learners no longer see this post.'),
        ),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = ref.watch(deskFeedProvider);
    final firstItems = _items(first.value?['items']);
    if (!_cursorSet && first.hasValue) {
      _cursor = first.value?['nextCursor'] as String?;
    }
    final guidelines = [
      for (final g in (first.value?['guidelines'] as List? ?? const [])) '$g',
    ];
    final posts = [...firstItems, ..._older];
    return DeskPage(
      title: 'Feed',
      subtitle:
          'The newest learner posts, as they were written. Hide one when it breaks the Community Guidelines; the author sees the reason.',
      pic: HmPic.meyReading,
      onRefresh: _refresh,
      children: [
        first.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskFeedProvider),
          ),
          data: (_) => posts.isEmpty
              ? const DeskCard(child: DeskState(message: 'No posts yet.'))
              : Column(
                  children: [
                    for (final p in posts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _PostCard(
                          p: p,
                          hidden:
                              p['hidden'] == true ||
                              _hiddenNow.contains('${p['id']}'),
                          onHide: () => _hide(p, guidelines),
                        ),
                      ),
                    if (_cursor != null)
                      DeskButton(
                        key: const Key('desk-feed-more'),
                        label: 'Load older posts',
                        primary: false,
                        busy: _loadingMore,
                        onPressed: _loadingMore ? null : _more,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.p,
    required this.hidden,
    required this.onHide,
  });
  final Map<String, dynamic> p;
  final bool hidden;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: DeskColors.muted);
    final images = [
      for (final i in (p['images'] as List? ?? const []))
        if (i is Map && i['url'] is String) '${i['url']}',
    ];
    final imageCount = (p['imageCount'] as num?)?.toInt() ?? 0;
    return DeskCard(
      key: Key('desk-post-${p['id']}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${p['authorName']}',
                style: const TextStyle(
                  color: DeskColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              DeskChip(
                feedPostKindLabels['${p['kind']}'] ?? '${p['kind']}',
                color: DeskColors.info,
              ),
              if (hidden) const DeskChip('Hidden', color: DeskColors.danger),
              Text('· ${deskAgo('${p['createdAt']}')}', style: muted),
            ],
          ),
          const SizedBox(height: 12),
          if ('${p['body']}'.isEmpty)
            const Text('(Photo post, no caption)', style: muted)
          else
            Text(
              '${p['body']}',
              style: TextStyle(
                color: hidden ? DeskColors.muted : DeskColors.text,
                height: 1.45,
              ),
            ),
          if (images.isNotEmpty || imageCount > 0) ...[
            const SizedBox(height: 12),
            _Photos(images: images, expected: imageCount, hidden: hidden),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${p['likeCount']} reactions · ${p['commentCount']} comments',
                style: muted,
              ),
              const Spacer(),
              if (!hidden)
                OutlinedButton.icon(
                  key: Key('desk-post-${p['id']}-hide'),
                  onPressed: onHide,
                  icon: const Icon(Icons.visibility_off_outlined, size: 18),
                  label: const Text('Hide'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A photo post's images for the moderator (signed links valid for 15 minutes; reload the list for fresh ones).
/// Hidden posts are blurred so staff are not shown removed content again by accident; tap to look.
class _Photos extends StatefulWidget {
  const _Photos({
    required this.images,
    required this.expected,
    required this.hidden,
  });
  final List<String> images;
  final int expected;
  final bool hidden;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  bool _reveal = false;

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Text(
        '${widget.expected} photo${widget.expected == 1 ? '' : 's'}. Could not load them; reload the list.',
        style: const TextStyle(color: DeskColors.muted),
      );
    }
    final blur = widget.hidden && !_reveal;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, url) in widget.images.indexed)
          Semantics(
            image: true,
            label: 'Photo ${i + 1} of ${widget.images.length}',
            child: InkWell(
              onTap: blur ? () => setState(() => _reveal = true) : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 160,
                  child: ImageFiltered(
                    enabled: blur,
                    imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      cacheWidth: 320,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: DeskColors.muted,
                        child: Center(child: Icon(Icons.broken_image_outlined)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
