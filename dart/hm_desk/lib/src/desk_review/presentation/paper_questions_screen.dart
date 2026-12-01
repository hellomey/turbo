// Review: questions read from official papers (r21 bolt D). Each one shows the question, its options, the answer taken
// from the official key (if there was one), the cropped figure picture and its source. A reviewer fixes mistakes,
// then approves or rejects. Nothing reaches learners before approval; pictures also need the setting
// papers.publish_figures.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class PaperQuestionStatusFilter extends Notifier<String> {
  @override
  String build() => 'pending';
  void set(String s) => state = s;
}

final paperQuestionStatusProvider =
    NotifierProvider<PaperQuestionStatusFilter, String>(
      PaperQuestionStatusFilter.new,
    );

final deskPaperQuestionsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>(
      (ref) => ref
          .watch(hmApiProvider)
          .deskPaperQuestions(status: ref.watch(paperQuestionStatusProvider)),
    );

class PaperQuestionsScreen extends ConsumerWidget {
  const PaperQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskPaperQuestionsProvider);
    final status = ref.watch(paperQuestionStatusProvider);
    final counts = Map<String, dynamic>.from(
      (data.value?['counts'] as Map?) ?? const {},
    );
    return DeskPage(
      title: 'Paper questions',
      subtitle:
          'Questions read from official papers. Check each one against the '
          'PDF it came from, fix anything the reader got wrong, then approve '
          'or reject. Only approved questions reach learners.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(deskPaperQuestionsProvider),
      stats: [
        DeskStat(
          label: 'Waiting',
          value: '${counts['pending'] ?? 0}',
          icon: Icons.hourglass_empty,
        ),
        DeskStat(
          label: 'Approved',
          value: '${counts['approved'] ?? 0}',
          icon: Icons.check_circle_outline,
        ),
        DeskStat(
          label: 'Rejected',
          value: '${counts['rejected'] ?? 0}',
          icon: Icons.block,
        ),
      ],
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final s in const ['pending', 'approved', 'rejected'])
              ChoiceChip(
                label: Text(s[0].toUpperCase() + s.substring(1)),
                selected: status == s,
                onSelected: (_) =>
                    ref.read(paperQuestionStatusProvider.notifier).set(s),
              ),
          ],
        ),
        const SizedBox(height: 12),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskPaperQuestionsProvider),
          ),
          data: (d) {
            final items = [
              for (final i in (d['items'] as List? ?? const []))
                Map<String, dynamic>.from(i as Map),
            ];
            if (items.isEmpty) {
              return const DeskState(message: 'No questions in this list.');
            }
            return Column(
              children: [for (final q in items) PaperQuestionCard(question: q)],
            );
          },
        ),
      ],
    );
  }
}

/// One question for review. Public so tests can pump it.
class PaperQuestionCard extends ConsumerStatefulWidget {
  const PaperQuestionCard({super.key, required this.question});
  final Map<String, dynamic> question;

  @override
  ConsumerState<PaperQuestionCard> createState() => _PaperQuestionCardState();
}

class _PaperQuestionCardState extends ConsumerState<PaperQuestionCard> {
  late final _stem = TextEditingController(text: '${widget.question['stem']}');
  late final Map<String, TextEditingController> _opts = {
    for (final o in (widget.question['options'] as List? ?? const []))
      '${(o as Map)['id']}': TextEditingController(text: '${o['text']}'),
  };
  late String? _answer = widget.question['correctOptionId'] as String?;
  late List<String> _images = [
    for (final u in (widget.question['imageUrls'] as List? ?? const [])) '$u',
  ];
  final _note = TextEditingController();
  bool _busy = false;
  String? _error;

  bool get _pending => widget.question['status'] == 'pending';

  @override
  void dispose() {
    _stem.dispose();
    _note.dispose();
    for (final c in _opts.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      ref.invalidate(deskPaperQuestionsProvider);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _err(e);
        });
      }
    }
  }

  Future<void> _save() => _run(
    () async => ref.read(hmApiProvider).updateDeskPaperQuestion(
      '${widget.question['id']}',
      {
        'stem': _stem.text.trim(),
        'options': [
          for (final e in _opts.entries)
            {'id': e.key, 'text': e.value.text.trim()},
        ],
        'correctOptionId': _answer,
        'imageUrls': _images,
      },
    ),
  );

  Future<void> _decide(String decision) => _run(() async {
    if (decision == 'approve') await _saveQuiet();
    await ref
        .read(hmApiProvider)
        .decideDeskPaperQuestion('${widget.question['id']}', {
          'decision': decision,
          if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        });
  });

  Future<void> _saveQuiet() => ref.read(hmApiProvider).updateDeskPaperQuestion(
    '${widget.question['id']}',
    {
      'stem': _stem.text.trim(),
      'options': [
        for (final e in _opts.entries)
          {'id': e.key, 'text': e.value.text.trim()},
      ],
      'correctOptionId': _answer,
      'imageUrls': _images,
    },
  );

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final text = Theme.of(context).textTheme;
    final fromKey = q['answerKeySource'] != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DeskCard(
        title:
            '${q['sourceTitle']}${q['year'] != null ? ' (${q['year']})' : ''}'
            ' · question ${q['questionNo']}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('pq-stem'),
              controller: _stem,
              enabled: _pending,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Question'),
            ),
            if (_images.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final u in _images)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            u,
                            key: Key('pq-image-$u'),
                            width: 320,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 320,
                              height: 80,
                              child: Center(child: Text('Picture not loading')),
                            ),
                          ),
                        ),
                        if (_pending)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              tooltip: 'Remove this picture',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(
                                () => _images = [..._images]..remove(u),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            for (final e in _opts.entries)
              Row(
                children: [
                  Radio<String>(
                    value: e.key,
                    // ignore: deprecated_member_use
                    groupValue: _answer,
                    // ignore: deprecated_member_use
                    onChanged: _pending
                        ? (v) => setState(() => _answer = v)
                        : null,
                  ),
                  Expanded(
                    child: TextField(
                      key: Key('pq-opt-${e.key}'),
                      controller: e.value,
                      enabled: _pending,
                      decoration: InputDecoration(labelText: 'Option ${e.key}'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 6),
            Text(
              _answer == null
                  ? 'No answer yet. Choose it from the official key before approving.'
                  : fromKey
                  ? 'Answer $_answer, from the official key.'
                  : 'Answer $_answer, set by a reviewer.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 4),
            SelectableText('Source: ${q['sourceUrl']}', style: text.bodySmall),
            if (q['answerKeySource'] != null)
              SelectableText(
                'Key: ${q['answerKeySource']}',
                style: text.bodySmall,
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_pending) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Note (optional, kept with the decision)',
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: const Key('pq-save'),
                    onPressed: _busy ? null : _save,
                    child: const Text('Save changes'),
                  ),
                  FilledButton(
                    key: const Key('pq-approve'),
                    onPressed: _busy ? null : () => _decide('approve'),
                    child: const Text('Approve'),
                  ),
                  TextButton(
                    key: const Key('pq-reject'),
                    onPressed: _busy ? null : () => _decide('reject'),
                    child: const Text('Reject'),
                  ),
                ],
              ),
            ] else if (q['reviewNote'] != null)
              Text('Note: ${q['reviewNote']}', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
