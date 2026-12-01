// Previous year question papers (BOLT-0136): official papers and answer keys from each exam body's own site, opened as a PDF. Practice them question by question in the PYQ Vault, or as a timed mock in Exam Hall.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import '../../study_map/application/study_providers.dart';
import '../../tracks/application/tracks_provider.dart';

import '../../common/ports.dart';

const paperKinds = {
  'question_paper': 'Question paper',
  'answer_key': 'Answer key',
  'final_key': 'Final answer key',
};

final papersProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String?>(
      (ref, exam) => ref.watch(hmApiProvider).listPapers(examCode: exam),
    );

class PapersScreen extends ConsumerStatefulWidget {
  const PapersScreen({super.key, this.initialExam, this.onOpenMocks});
  final String? initialExam;

  /// Opens Exam Hall mocks. Hidden when null.
  final VoidCallback? onOpenMocks;

  @override
  ConsumerState<PapersScreen> createState() => _PapersScreenState();
}

class _PapersScreenState extends ConsumerState<PapersScreen> {
  late String? _exam = widget.initialExam;

  @override
  void initState() {
    super.initState();
    // Open on the learner's main exam, never on a fixed exam.
    if (_exam == null) {
      ref.read(mainExamCodeProvider.future).then((code) {
        if (mounted && code != null && _exam == null) {
          setState(() => _exam = code);
        }
      }, onError: (Object _) {});
    }
  }

  String? _kind;

  Future<void> _open(Map<String, dynamic> p) async {
    final ok = await ref.read(linkOpenerProvider).open('${p['fileUrl']}');
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the PDF.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final papers = ref.watch(papersProvider(_exam));
    return HmScreen(
      title: 'Question papers',
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(papersProvider(_exam)),
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            const HmMeySays(
              text:
                  'Past question papers and answer keys, straight from the official exam site. Try one as a timed mock, then check the key.',
              pose: HmPic.meyReading,
            ),
            if (widget.onOpenMocks != null) ...[
              const SizedBox(height: HmSpace.md),
              HmSecondaryButton(
                key: const Key('papers-open-mocks'),
                label: 'Take a timed mock in Exam Hall',
                icon: Icons.timer_outlined,
                onPressed: widget.onOpenMocks,
              ),
            ],
            const SizedBox(height: HmSpace.md),
            Wrap(
              spacing: HmSpace.xs,
              runSpacing: HmSpace.xs,
              children: [
                ChoiceChip(
                  key: const Key('papers-exam-all'),
                  label: const Text('All exams'),
                  selected: _exam == null,
                  onSelected: (_) => setState(() => _exam = null),
                ),
                // Plan v2: one chip per exam that has papers (any exam body).
                for (final code in {
                  ...?ref
                      .watch(papersProvider(null))
                      .value
                      ?.map((x) => '${x['examCode']}'),
                })
                  ChoiceChip(
                    key: Key('papers-exam-$code'),
                    label: Text(examName(code)),
                    selected: _exam == code,
                    onSelected: (_) => setState(() => _exam = code),
                  ),
              ],
            ),
            const SizedBox(height: HmSpace.xs),
            Wrap(
              spacing: HmSpace.xs,
              children: [
                ChoiceChip(
                  label: const Text('Papers and keys'),
                  selected: _kind == null,
                  onSelected: (_) => setState(() => _kind = null),
                ),
                ChoiceChip(
                  key: const Key('papers-kind-question'),
                  label: const Text('Question papers'),
                  selected: _kind == 'question_paper',
                  onSelected: (_) => setState(() => _kind = 'question_paper'),
                ),
                ChoiceChip(
                  key: const Key('papers-kind-key'),
                  label: const Text('Answer keys'),
                  selected: _kind == 'key',
                  onSelected: (_) => setState(() => _kind = 'key'),
                ),
              ],
            ),
            const SizedBox(height: HmSpace.md),
            papers.when(
              loading: () => const HmSkeletonList(label: 'Loading papers'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(papersProvider(_exam)),
              ),
              data: (all) {
                final list = [
                  for (final x in all)
                    if (_kind == null ||
                        (_kind == 'key' && '${x['kind']}'.endsWith('key')) ||
                        x['kind'] == _kind)
                      x,
                ];
                if (list.isEmpty) {
                  return const HmEmptyView(
                    title: 'No papers here yet',
                    message:
                        'Papers appear after our team checks each one against tnpsc.gov.in.',
                  );
                }
                final byYear = <String, List<Map<String, dynamic>>>{};
                for (final x in list) {
                  (byYear['${x['year'] ?? 'Other years'}'] ??= []).add(x);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final y in byYear.entries) ...[
                      HmSectionTitle(y.key),
                      for (final x in y.value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: HmSpace.sm),
                          child: HmCard(
                            key: Key('paper-${x['id']}'),
                            onTap: () => _open(x),
                            semanticLabel:
                                '${x['title']}, ${paperKinds[x['kind']] ?? ''}. Opens the PDF.',
                            child: Row(
                              children: [
                                Icon(
                                  '${x['kind']}'.endsWith('key')
                                      ? Icons.fact_check_outlined
                                      : Icons.description_outlined,
                                  color: p.primary,
                                  size: 32,
                                ),
                                const SizedBox(width: HmSpace.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${x['title']}',
                                        style: text.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          HmTag(
                                            label: examName(x['examCode']),
                                            dense: true,
                                          ),
                                          HmTag(
                                            label:
                                                paperKinds[x['kind']] ??
                                                '${x['kind']}',
                                            dense: true,
                                          ),
                                          if (x['language'] == 'ta')
                                            const HmTag(
                                              label: 'Tamil',
                                              dense: true,
                                            ),
                                          if (x['language'] == 'both')
                                            const HmTag(
                                              label: 'Tamil and English',
                                              dense: true,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.open_in_new_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                    ],
                    Text(
                      'Source: tnpsc.gov.in. Always confirm answers with the official final key.',
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
