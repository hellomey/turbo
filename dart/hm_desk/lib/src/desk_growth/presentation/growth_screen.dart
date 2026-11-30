// Desk Growth (plan v2 Phase 4): real per-day counts for the last 30 days in India time. OPS or ADMIN.
// Aggregates only: no names, no ids. Days with nothing show as zero, never as an estimate.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final deskGrowthProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskGrowth(),
);

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

/// What each series counts, in plain words.
const growthHelp = {
  'signups': 'New accounts with an email. Guests are not counted.',
  'activeLearners':
      'Learners who practised, studied a lesson, ran a focus session or started a mock that day. Each counted once.',
  'posts': 'Posts written in the feed. Reposts are not counted.',
  'comments': 'Comments on feed posts.',
  'focusMinutes': 'Server-checked focus time, by the day the session started.',
  'proPurchases': 'Paid and verified Pro orders.',
};

const _icons = {
  'signups': Icons.person_add_alt_1_outlined,
  'activeLearners': Icons.local_fire_department_outlined,
  'posts': Icons.dynamic_feed_outlined,
  'comments': Icons.chat_bubble_outline_rounded,
  'focusMinutes': Icons.timer_outlined,
  'proPurchases': Icons.workspace_premium_outlined,
};

class GrowthSeries {
  GrowthSeries(Map<String, dynamic> m)
    : key = '${m['key']}',
      label = '${m['label']}',
      points = [
        for (final p in (m['points'] as List? ?? const [])) (p as num).toInt(),
      ],
      total = (m['total'] as num?)?.toInt() ?? 0,
      peak = m['totalKind'] == 'peak';
  final String key;
  final String label;
  final List<int> points;
  final int total;
  final bool peak;

  int get today => points.isEmpty ? 0 : points.last;
  String get totalLabel => peak ? 'Busiest day' : '30-day total';
}

class GrowthScreen extends ConsumerWidget {
  const GrowthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskGrowthProvider);
    final days = [
      for (final d in (data.value?['days'] as List? ?? const [])) '$d',
    ];
    final series = [
      for (final s in (data.value?['series'] as List? ?? const []))
        if (s is Map) GrowthSeries(s.cast<String, dynamic>()),
    ];
    GrowthSeries? find(String k) {
      for (final s in series) {
        if (s.key == k) return s;
      }
      return null;
    }

    String v(String k, int Function(GrowthSeries) f) {
      final s = find(k);
      return s == null ? '–' : '${f(s)}';
    }

    final hero = find('activeLearners');
    final rest = [
      for (final s in series)
        if (s.key != 'activeLearners') s,
    ];
    return DeskPage(
      title: 'Growth',
      subtitle:
          'Real daily counts for the last 30 days, India time. Totals only; no person is named.',
      pic: HmPic.meyCheer,
      onRefresh: () async => ref.invalidate(deskGrowthProvider),
      stats: [
        DeskStat(
          label: 'Active today',
          value: v('activeLearners', (s) => s.today),
          icon: Icons.local_fire_department_outlined,
        ),
        DeskStat(
          label: 'Sign-ups, 30 days',
          value: v('signups', (s) => s.total),
          icon: Icons.person_add_alt_1_outlined,
        ),
        DeskStat(
          label: 'Posts, 30 days',
          value: v('posts', (s) => s.total),
          icon: Icons.dynamic_feed_outlined,
        ),
        DeskStat(
          label: 'Pro purchases, 30 days',
          value: v('proPurchases', (s) => s.total),
          icon: Icons.workspace_premium_outlined,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskGrowthProvider),
          ),
          data: (_) => series.isEmpty
              ? const DeskCard(
                  child: DeskState(message: 'No numbers to show yet.'),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hero != null)
                      _SeriesCard(s: hero, days: days, chartHeight: 140),
                    for (var i = 0; i < rest.length; i += 2) ...[
                      const SizedBox(height: 20),
                      DeskGrid(
                        children: [
                          _SeriesCard(s: rest[i], days: days),
                          if (i + 1 < rest.length)
                            _SeriesCard(s: rest[i + 1], days: days),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _SeriesCard extends StatelessWidget {
  const _SeriesCard({
    required this.s,
    required this.days,
    this.chartHeight = 72,
  });
  final GrowthSeries s;
  final List<String> days;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    final empty = s.points.every((p) => p == 0);
    return DeskCard(
      key: Key('growth-${s.key}'),
      title: s.label,
      subtitle: growthHelp[s.key],
      trailing: Icon(
        _icons[s.key] ?? Icons.insights_outlined,
        color: DeskColors.muted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Figure(label: s.totalLabel, value: '${s.total}'),
              _Figure(label: 'Today', value: '${s.today}'),
            ],
          ),
          const SizedBox(height: 16),
          if (empty)
            const Text(
              'Nothing yet in these 30 days.',
              style: TextStyle(color: DeskColors.muted),
            )
          else
            GrowthBars(
              points: s.points,
              days: days,
              height: chartHeight,
              label: s.label,
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: DeskColors.text,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: DeskColors.muted, fontSize: 13),
      ),
    ],
  );
}

/// One bar per day, oldest on the left, today in amber. Each bar has a tooltip with the date and count, and the
/// whole chart reads as one sentence for screen readers.
class GrowthBars extends StatelessWidget {
  const GrowthBars({
    super.key,
    required this.points,
    required this.days,
    required this.label,
    this.height = 72,
  });
  final List<int> points;
  final List<String> days;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final max = points.fold<int>(0, (a, b) => b > a ? b : a);
    final first = days.isEmpty ? '' : days.first;
    final last = days.isEmpty ? '' : days.last;
    return Semantics(
      label:
          '$label per day from $first to $last. Highest $max. Today ${points.isEmpty ? 0 : points.last}.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++)
                  Expanded(
                    child: Tooltip(
                      message:
                          '${i < days.length ? days[i] : ''}: ${points[i]}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Container(
                          height: max == 0
                              ? 2
                              : (points[i] / max * height).clamp(2, height),
                          decoration: BoxDecoration(
                            color: i == points.length - 1
                                ? DeskColors.amber
                                : DeskColors.amber.withValues(alpha: 0.45),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                first,
                style: const TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                last,
                style: const TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
