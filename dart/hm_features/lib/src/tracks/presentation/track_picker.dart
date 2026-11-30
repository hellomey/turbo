import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/tracks_provider.dart';
import '../domain/track_models.dart';

/// Pick a main exam (and up to 2 more) from the whole catalogue: search, category chips, then exam cards.
/// Used by onboarding and by "Change my exams".
class TrackPicker extends ConsumerStatefulWidget {
  const TrackPicker({
    super.key,
    required this.main,
    required this.others,
    required this.onMain,
    required this.onToggleOther,
    this.maxOthers = 2,
    this.onlyForMinors = false,
  });

  final String? main;
  final List<String> others;
  final ValueChanged<String> onMain;
  final ValueChanged<String> onToggleOther;
  final int maxOthers;

  /// Show only exams with audience=minor (an approved under-18).
  final bool onlyForMinors;

  @override
  ConsumerState<TrackPicker> createState() => _TrackPickerState();
}

class _TrackPickerState extends ConsumerState<TrackPicker> {
  TrackCategory? _category;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(tracksProvider);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return tracks.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(HmSpace.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => HmErrorView(
        message: messageOf(e),
        onRetry: () => ref.invalidate(tracksProvider),
      ),
      data: (every) {
        final all = widget.onlyForMinors
            ? every.where((t) => t.forMinors).toList()
            : every;
        if (all.isEmpty) {
          return const Text('No exams yet. Please try again later.');
        }
        final present = TrackCategory.values
            .where((c) => all.any((t) => t.category == c))
            .toList();
        TrackView? byCode(String? code) {
          for (final t in all) {
            if (t.code == code) return t;
          }
          return null;
        }

        final cat = _category ?? byCode(widget.main)?.category ?? present.first;
        final q = _q.trim().toLowerCase();
        final shown = all
            .where(
              (t) => q.isEmpty
                  ? t.category == cat
                  : '${t.name} ${t.conductingBody}'.toLowerCase().contains(q),
            )
            .toList();
        final full = widget.others.length >= widget.maxOthers;
        final mainTrack = byCode(widget.main);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('track-search'),
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search: SSC, NEET, CA, UPSC...',
              ),
            ),
            const SizedBox(height: HmSpace.md),
            if (q.isEmpty)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final c in present)
                      Padding(
                        padding: const EdgeInsets.only(right: HmSpace.sm),
                        child: ChoiceChip(
                          key: Key('cat-${c.wire}'),
                          avatar: Icon(c.icon, size: 18),
                          label: Text(c.label),
                          selected: c == cat,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: HmSpace.md),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.all(HmSpace.lg),
                child: Text('No exam matches. Try another word.'),
              ),
            for (final t in shown) ...[
              _TrackCard(
                track: t,
                isMain: widget.main == t.code,
                isOther: widget.others.contains(t.code),
                canAddOther:
                    widget.main != null &&
                    widget.main != t.code &&
                    (!full || widget.others.contains(t.code)),
                onMain: () => widget.onMain(t.code),
                onOther: () => widget.onToggleOther(t.code),
              ),
              const SizedBox(height: HmSpace.sm),
            ],
            if (mainTrack != null) ...[
              const SizedBox(height: HmSpace.sm),
              Text(
                'Main exam: ${mainTrack.name}'
                '${widget.others.isEmpty ? '' : ', plus ${widget.others.length} more'}',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.isMain,
    required this.isOther,
    required this.canAddOther,
    required this.onMain,
    required this.onOther,
  });

  final TrackView track;
  final bool isMain;
  final bool isOther;
  final bool canAddOther;
  final VoidCallback onMain;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Semantics(
      selected: isMain,
      button: true,
      label:
          '${track.name}, ${track.conductingBody}${isMain ? ', main exam' : ''}',
      child: Material(
        color: isMain ? HmTint.amber : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HmRadius.lg),
          side: BorderSide(
            color: isMain ? p.primary : p.outline,
            width: isMain ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: Key('track-${track.code}'),
          borderRadius: BorderRadius.circular(HmRadius.lg),
          onTap: onMain,
          child: Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(HmRadius.md),
                  child: HmPicture(trackPic(track), width: 52, height: 52),
                ),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.name,
                        style: text.titleMedium?.copyWith(
                          fontWeight: isMain
                              ? FontWeight.w900
                              : FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: HmSpace.xs,
                        runSpacing: HmSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            track.conductingBody,
                            style: text.bodySmall?.copyWith(color: p.textMuted),
                          ),
                          HmTag(
                            label: track.live
                                ? 'Full course'
                                : 'Syllabus and practice',
                            dense: true,
                            color: track.live ? HmTint.mint : HmTint.sky,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isMain)
                  Icon(Icons.check_circle_rounded, color: p.primary, size: 30)
                else if (canAddOther)
                  IconButton(
                    key: Key('add-${track.code}'),
                    tooltip: isOther ? 'Remove' : 'Add as another exam',
                    icon: Icon(
                      isOther
                          ? Icons.remove_circle_rounded
                          : Icons.add_circle_outline_rounded,
                    ),
                    onPressed: onOther,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
