// Ops: Mock tests (R25). For each exam, the paper pattern against the reviewed questions we have, the live mocks,
// what is missing, and "Build mocks now". The daily job does the same on its own; the API audits manual runs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final mockCoverageProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskMockCoverage(),
);

String _err(Object e) => e is HmApiException
    ? e.message
    : 'Could not reach the server. Check the connection and try again.';

List<Map<String, dynamic>> _list(Object? v) => [
  for (final i in (v as List? ?? const [])) Map<String, dynamic>.from(i as Map),
];

int _n(Object? v) => (v as num?)?.toInt() ?? 0;

class MocksDeskScreen extends ConsumerStatefulWidget {
  const MocksDeskScreen({super.key});

  @override
  ConsumerState<MocksDeskScreen> createState() => _MocksDeskState();
}

class _MocksDeskState extends ConsumerState<MocksDeskScreen> {
  bool _busy = false;
  String? _note;
  bool _failed = false;

  Future<void> _build() async {
    setState(() {
      _busy = true;
      _note = null;
      _failed = false;
    });
    try {
      final r = await ref.read(hmApiProvider).deskBuildMocks();
      _note =
          'Added ${_n(r['created'])} mocks, retired ${_n(r['archived'])}.'
          '${r['done'] == true ? '' : ' Some exams are left: press again.'}';
      ref.invalidate(mockCoverageProvider);
    } on Object catch (e) {
      _note = _err(e);
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(mockCoverageProvider);
    final items = _list(data.value?['items']);
    int sum(String key) => items.fold(0, (n, r) => n + _n(r[key]));
    return DeskPage(
      title: 'Mock tests',
      subtitle:
          'Mocks are built from published questions only, in each exam\'s paper '
          'pattern. This runs every night; you can also run it now.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(mockCoverageProvider),
      stats: [
        DeskStat(
          label: 'Full mocks',
          value: '${sum('liveFull')}',
          icon: Icons.fact_check_outlined,
        ),
        DeskStat(
          label: 'Sectional tests',
          value: '${sum('liveSectional')}',
          icon: Icons.segment_outlined,
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              key: const Key('mocks-build'),
              onPressed: _busy ? null : _build,
              child: Text(_busy ? 'Building' : 'Build mocks now'),
            ),
            if (_note != null)
              Text(
                _note!,
                style: _failed
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 16),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(mockCoverageProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskState(
                  message: 'No published exams yet. Publish one in Tracks.',
                )
              : Column(
                  children: [
                    for (final r in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamMocks(row: r),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ExamMocks extends StatelessWidget {
  const _ExamMocks({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final paper = row['paperName'] as String?;
    return DeskCard(
      title: '${row['examName']}',
      subtitle: paper == null
          ? 'No paper pattern'
          : row['practice'] == true
          ? '$paper. Learners see these as practice tests.'
          : paper,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_n(row['liveFull'])} full (${_n(row['liveFree'])} free) · '
              '${_n(row['liveSectional'])} sectional · '
              '${_n(row['archived'])} retired',
            ),
            for (final s in _list(row['sections']))
              Text(
                '${s['name']}: ${_n(s['available'])} questions, '
                '${_n(s['needed'])} needed',
                style: text.bodySmall,
              ),
            if (row['missing'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${row['missing']}'),
              ),
          ],
        ),
      ),
    );
  }
}
