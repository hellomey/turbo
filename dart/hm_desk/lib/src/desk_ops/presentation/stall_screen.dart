import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import 'sticker_codes_screen.dart';

/// `GET /v1/desk/stall`, refreshed by pull or the refresh button.
final stallStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).getStallStats(),
);

/// Stall dashboard (BOLT-0122): how many visitors started, finished and passed the Expo Challenge, how many sticker
/// codes exist and how many were handed out, the last codes redeemed, and this week's real leaderboard.
class StallScreen extends ConsumerWidget {
  const StallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(stallStatsProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stall'),
        actions: [
          IconButton(
            key: const Key('stall-refresh'),
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(stallStatsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('stall-check-code'),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const StickerCodesScreen()),
          );
          ref.invalidate(stallStatsProvider);
        },
        icon: const Icon(Icons.verified_outlined),
        label: const Text('Check a code'),
      ),
      body: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(stallStatsProvider),
            child: Text(
              '${e is HmApiException ? e.message : 'Could not load the stall.'} Try again',
            ),
          ),
        ),
        data: (s) {
          int n(String k) => s[k] is int ? s[k] as int : 0;
          final recent = [
            for (final r in (s['recentRedemptions'] as List? ?? const []))
              if (r is Map) r,
          ];
          final board = [
            for (final r in (s['leaderboard'] as List? ?? const []))
              if (r is Map) r,
          ];
          final tiles = [
            ('Started', n('challengesStarted'), HmTint.cream),
            ('Finished', n('challengesSubmitted'), HmTint.sky),
            ('Passed', n('challengesPassed'), HmTint.mint),
            ('Codes issued', n('codesIssued'), HmTint.amber),
            ('Stickers given', n('codesRedeemed'), HmTint.coral),
          ];
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(stallStatsProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (label, value, tint) in tiles)
                      SizedBox(
                        width: 168,
                        child: HmCard(
                          key: Key('stall-$label'),
                          color: tint,
                          semanticLabel: '$label: $value',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$value',
                                style: text.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(label, style: text.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'A code is issued only for a pass without leaving the app. One code per person, and each code '
                  'gives one sticker.',
                  style: text.bodySmall,
                ),
                const HmSectionTitle('Last stickers given'),
                if (recent.isEmpty)
                  Text('None yet.', style: text.bodyMedium)
                else
                  HmCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final r in recent)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.check_circle_rounded),
                            title: Text(
                              '${r['code']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            trailing: Text(
                              _ist('${r['redeemedAt']}'),
                              style: text.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                const HmSectionTitle('This week\'s leaderboard'),
                if (board.isEmpty)
                  Text(
                    'Nobody has joined this week\'s board yet. Only users who opt in appear here.',
                    style: text.bodyMedium,
                  )
                else
                  HmCard(
                    key: const Key('stall-leaderboard'),
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final r in board)
                          ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: HmTint.amber,
                              child: Text(
                                '${r['rank']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            title: Text('${r['displayName']}'),
                            trailing: Text(
                              '${r['xp']} XP',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "14:05, 10 Dec" in India time.
String _ist(String iso) {
  final t = DateTime.tryParse(iso);
  if (t == null) return '';
  final l = t.toUtc().add(const Duration(hours: 5, minutes: 30));
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(l.hour)}:${two(l.minute)}, ${l.day} ${months[l.month - 1]}';
}
