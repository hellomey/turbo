// Ops: Question papers (BOLT-0136). Start a fetch from tnpsc.gov.in on the papers service (Render), watch it, then
// publish or hide each paper. Papers arrive hidden.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const _exams = {
  'tnpsc-group-4': 'Group 4',
  'tnpsc-group-2': 'Group 2',
  'tnpsc-group-2a': 'Group 2A',
  'tnpsc-group-1': 'Group 1',
  'tnpsc-other': 'Other',
};

const _kinds = {
  'question_paper': 'Question paper',
  'answer_key': 'Answer key',
  'final_key': 'Final key',
};

class PapersFilter extends Notifier<String?> {
  @override
  String? build() => 'hidden';
  void set(String? s) => state = s;
}

final papersFilterProvider = NotifierProvider<PapersFilter, String?>(
  PapersFilter.new,
);

final deskPapersProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref
      .watch(hmApiProvider)
      .deskPapers(status: ref.watch(papersFilterProvider)),
);

final papersServiceProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).papersServiceStatus(),
);

class PapersDeskScreen extends ConsumerStatefulWidget {
  const PapersDeskScreen({super.key});
  @override
  ConsumerState<PapersDeskScreen> createState() => _PapersDeskScreenState();
}

class _PapersDeskScreenState extends ConsumerState<PapersDeskScreen> {
  Timer? _poll;
  bool _starting = false;

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// While a fetch runs, check every 15 seconds (this also keeps the free instance awake).
  void _watch() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) async {
      ref.invalidate(papersServiceProvider);
      ref.invalidate(deskPapersProvider);
      final s = await ref
          .read(papersServiceProvider.future)
          .catchError((_) => <String, dynamic>{});
      final running =
          (s['service'] is Map) && (s['service'] as Map)['running'] == true;
      if (!running) _poll?.cancel();
    });
  }

  Future<void> _run() async {
    setState(() => _starting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(hmApiProvider).runPapersService();
      messenger.showSnackBar(SnackBar(content: Text('${r['message']}')));
      _watch();
    } on HmApiException catch (e) {
      // The free instance may still be waking up; the fetch usually starts anyway. Keep watching.
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.isNetwork
                ? 'Waking the papers service. Status updates here in a minute.'
                : e.message,
          ),
        ),
      );
      if (e.isNetwork) _watch();
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _set(String id, String status) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(hmApiProvider).setPaperStatus(id, status);
      ref.invalidate(deskPapersProvider);
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final papers = ref.watch(deskPapersProvider);
    final service = ref.watch(papersServiceProvider);
    final filter = ref.watch(papersFilterProvider);
    final counts = papers.value?['counts'] as Map?;
    final svc = service.value;
    final run = svc?['service'] is Map ? svc!['service'] as Map : null;
    final items = [
      for (final p in (papers.value?['items'] as List? ?? const []))
        if (p is Map) p,
    ];
    return DeskPage(
      title: 'Question papers',
      subtitle:
          'Official TNPSC papers and answer keys from tnpsc.gov.in, stored on Cloudinary. New papers arrive hidden; publish each one after checking it.',
      pic: HmPic.meyReading,
      onRefresh: () async {
        ref.invalidate(deskPapersProvider);
        ref.invalidate(papersServiceProvider);
      },
      actions: [
        DeskButton(
          key: const Key('papers-run'),
          label: 'Fetch new papers',
          icon: Icons.cloud_download_outlined,
          busy: _starting,
          onPressed: svc?['configured'] == false ? null : _run,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Published',
          value: '${counts?['published'] ?? '–'}',
          icon: Icons.public_rounded,
          valueColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Hidden',
          value: '${counts?['hidden'] ?? '–'}',
          icon: Icons.visibility_off_outlined,
        ),
        DeskStat(
          label: 'Papers service',
          value: svc == null
              ? '–'
              : svc['configured'] != true
              ? 'Not set up'
              : run?['running'] == true
              ? 'Fetching'
              : svc['reachable'] == true
              ? 'Ready'
              : 'Asleep',
          icon: Icons.dns_outlined,
          sub: run?['finishedAt'] != null
              ? 'Last run ${deskAgo('${run!['finishedAt']}')}'
              : null,
        ),
      ],
      children: [
        if (svc?['configured'] == false)
          const DeskCard(
            title: 'Set up the papers service',
            child: Text(
              'Deploy services/papers on Render (see its README), then set PAPERS_SERVICE_URL and PAPERS_SERVICE_SECRET on the API in Vercel.',
              style: TextStyle(color: DeskColors.text),
            ),
          ),
        if (run != null)
          DeskCard(
            title: 'Last fetch',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Links found: ${run['found'] ?? 0} · new this run: ${run['new'] ?? 0} · stored: ${run['uploaded'] ?? 0} · errors: ${run['errors'] ?? 0}',
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final line
                    in (run['log'] as List? ?? const []).reversed.take(6))
                  Text(
                    '$line',
                    style: const TextStyle(
                      color: DeskColors.muted,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        SegmentedButton<String?>(
          segments: const [
            ButtonSegment(value: 'hidden', label: Text('Hidden')),
            ButtonSegment(value: 'published', label: Text('Published')),
            ButtonSegment(value: null, label: Text('All')),
          ],
          selected: {filter},
          showSelectedIcon: false,
          onSelectionChanged: (s) =>
              ref.read(papersFilterProvider.notifier).set(s.first),
        ),
        DeskCard(
          child: papers.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(deskPapersProvider),
            ),
            data: (_) => items.isEmpty
                ? const DeskState(
                    message: 'No papers here. Fetch new papers to start.',
                  )
                : Column(
                    children: [
                      for (final p in items)
                        Container(
                          key: Key('desk-paper-${p['id']}'),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: DeskColors.border),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${p['title']}',
                                      style: const TextStyle(
                                        color: DeskColors.text,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        DeskChip(
                                          _exams['${p['examCode']}'] ??
                                              '${p['examCode']}',
                                          color: DeskColors.muted,
                                        ),
                                        DeskChip(
                                          _kinds['${p['kind']}'] ??
                                              '${p['kind']}',
                                          color: DeskColors.muted,
                                        ),
                                        if (p['year'] != null)
                                          DeskChip(
                                            '${p['year']}',
                                            color: DeskColors.muted,
                                          ),
                                        DeskChip(
                                          '${((p['bytes'] as int? ?? 0) / 1048576).toStringAsFixed(1)} MB',
                                          color: DeskColors.muted,
                                        ),
                                      ],
                                    ),
                                    SelectableText(
                                      '${p['sourceUrl']}',
                                      style: const TextStyle(
                                        color: DeskColors.amber,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              p['status'] == 'published'
                                  ? DeskButton(
                                      label: 'Hide',
                                      primary: false,
                                      onPressed: () =>
                                          _set('${p['id']}', 'hidden'),
                                    )
                                  : DeskButton(
                                      key: Key('publish-${p['id']}'),
                                      label: 'Publish',
                                      onPressed: () =>
                                          _set('${p['id']}', 'published'),
                                    ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
