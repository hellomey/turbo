// Squads (BOLT-0133): find a squad near you or for your exam, join, chat, see who is studying, nudge, rank.
import 'dart:async';
import '../../tracks/application/tracks_provider.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../application/chats_provider.dart';
import 'rooms_screens.dart';

/// Tamil Nadu's 38 districts (contract `District`).
const tnDistricts = [
  'Ariyalur',
  'Chengalpattu',
  'Chennai',
  'Coimbatore',
  'Cuddalore',
  'Dharmapuri',
  'Dindigul',
  'Erode', //
  'Kallakurichi',
  'Kancheepuram',
  'Kanyakumari',
  'Karur',
  'Krishnagiri',
  'Madurai',
  'Mayiladuthurai',
  'Nagapattinam',
  'Namakkal',
  'Nilgiris',
  'Perambalur',
  'Pudukkottai',
  'Ramanathapuram',
  'Ranipet',
  'Salem',
  'Sivaganga',
  'Tenkasi',
  'Thanjavur',
  'Theni',
  'Thoothukudi',
  'Tiruchirappalli',
  'Tirunelveli',
  'Tirupathur',
  'Tiruppur',
  'Tiruvallur',
  'Tiruvannamalai',
  'Tiruvarur',
  'Vellore',
  'Viluppuram',
  'Virudhunagar',
];

const squadExamNames = {
  'tnpsc-group-4': 'Group 4',
  'tnpsc-group-2': 'Group 2',
  'tnpsc-group-2a': 'Group 2A',
  'tnpsc-group-1': 'Group 1',
};

String _examName(Object? code) => examName(code);

String errorText(Object e) {
  if (e is HmApiException && e.details['reason'] is String) {
    return e.details['reason'] as String;
  }
  return messageOf(e);
}

final mySquadsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hmApiProvider).mySquads(),
);

final myDistrictProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(hmApiProvider).myDistrict(),
);

final myNudgesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hmApiProvider).myNudges(),
);

final discoverProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>(
      (ref, scope) => ref.watch(hmApiProvider).discoverSquads(scope: scope),
    );

final squadRankingProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).squadRanking(),
);

final squadDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).squadDetail(id),
    );

/// Squads home: nudges for me, my squads, then squads to join (near me, my exam, all) and this week's ranking.
class SquadsHome extends ConsumerStatefulWidget {
  const SquadsHome({
    super.key,
    required this.onOpenSquad,
    this.onBackToToday,
    this.onOpenRankings,
  });
  final ValueChanged<String> onOpenSquad;
  final VoidCallback? onBackToToday;

  /// Opens the people rankings (hours and Points). Hidden when null.
  final VoidCallback? onOpenRankings;

  @override
  ConsumerState<SquadsHome> createState() => _SquadsHomeState();
}

class _SquadsHomeState extends ConsumerState<SquadsHome> {
  String _scope = 'nearby';

  void _refresh() {
    ref.invalidate(mySquadsProvider);
    ref.invalidate(myNudgesProvider);
    ref.invalidate(discoverProvider(_scope));
    ref.invalidate(squadRankingProvider);
  }

  Future<void> _join(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final s = await ref.read(hmApiProvider).joinSquad(squadId: id);
      _refresh();
      widget.onOpenSquad('${s['id']}');
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  Future<void> _joinByCode() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final s = await ref.read(hmApiProvider).joinSquad(inviteCode: code);
      _refresh();
      widget.onOpenSquad('${s['id']}');
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  Future<void> _create() async {
    final created = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CreateSquadScreen()),
    );
    if (created == null) return;
    _refresh();
    widget.onOpenSquad(created);
  }

  Future<void> _pickDistrict() async {
    final d = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const DistrictPicker(),
    );
    if (d == null) return;
    await ref.read(hmApiProvider).setMyDistrict(d);
    ref.invalidate(myDistrictProvider);
    ref.invalidate(discoverProvider(_scope));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final mine = ref.watch(mySquadsProvider);
    final nudges = ref.watch(myNudgesProvider);
    final district = ref.watch(myDistrictProvider);
    final found = ref.watch(discoverProvider(_scope));
    final ranking = ref.watch(squadRankingProvider);
    final mineList = mine.value ?? const [];
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Squads'),
        actions: [
          IconButton(
            key: const Key('squads-join-code'),
            tooltip: 'Join with a code',
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: _joinByCode,
          ),
        ],
      ),
      floatingActionButton: mineList.length < 3
          ? FloatingActionButton.extended(
              key: const Key('squads-create'),
              onPressed: _create,
              icon: const Icon(Icons.group_add_rounded),
              label: const Text('Start a squad'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.md,
            HmSpace.lg,
            96,
          ),
          children: [
            for (final n in nudges.value ?? const <Map<String, dynamic>>[])
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: HmCard(
                  key: Key('nudge-${n['id']}'),
                  highlighted: true,
                  child: Row(
                    children: [
                      const Icon(Icons.alarm_rounded),
                      const SizedBox(width: HmSpace.md),
                      Expanded(
                        child: Text(
                          '${n['from']} from ${n['squadName']} says: time to study!',
                          style: text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if ((nudges.value ?? const []).isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    await ref.read(hmApiProvider).seenNudges();
                    ref.invalidate(myNudgesProvider);
                  },
                  child: const Text('Got it'),
                ),
              ),
            const HmMeySays(
              text:
                  'Study together. Squads see who is studying now, cheer each other on, and climb the weekly board.',
              pose: HmPic.meySquad,
            ),
            const SizedBox(height: HmSpace.lg),
            HmSectionTitle(
              'My squads',
              trailing: Text(
                '${mineList.length}/3',
                style: text.labelLarge?.copyWith(color: p.textMuted),
              ),
            ),
            mine.when(
              loading: () => const HmSkeletonList(label: 'Loading your squads'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(mySquadsProvider),
              ),
              data: (list) => list.isEmpty
                  ? Text(
                      'You are not in a squad yet. Join one below or start your own.',
                      style: text.bodyLarge?.copyWith(color: p.textMuted),
                    )
                  : Column(
                      children: [
                        for (final s in list)
                          _SquadCard(
                            s: s,
                            action: 'Open',
                            onTap: () => widget.onOpenSquad('${s['id']}'),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('Find a squad'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'nearby', label: Text('Near me')),
                ButtonSegment(value: 'exam', label: Text('My exam')),
                ButtonSegment(value: 'all', label: Text('All')),
              ],
              selected: {_scope},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _scope = s.first),
            ),
            const SizedBox(height: HmSpace.sm),
            if (_scope == 'nearby')
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: HmSpace.xs),
                    Expanded(
                      child: Text(
                        district.value == null
                            ? 'Pick your district to see squads near you.'
                            : 'Near you: ${district.value}',
                        style: text.bodyMedium,
                      ),
                    ),
                    TextButton(
                      key: const Key('squads-district'),
                      onPressed: _pickDistrict,
                      child: Text(district.value == null ? 'Pick' : 'Change'),
                    ),
                  ],
                ),
              ),
            found.when(
              loading: () => const HmSkeletonList(label: 'Finding squads'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(discoverProvider(_scope)),
              ),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: HmSpace.md),
                      child: Text(
                        _scope == 'nearby'
                            ? 'No open squads near you yet. Start the first one!'
                            : 'No open squads here yet. Start the first one!',
                        style: text.bodyLarge?.copyWith(color: p.textMuted),
                      ),
                    )
                  : Column(
                      children: [
                        for (final s in list)
                          _SquadCard(
                            s: s,
                            action: mineList.length >= 3 ? null : 'Join',
                            onTap: mineList.length >= 3
                                ? null
                                : () => _join('${s['id']}'),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('This week: squad ranking'),
            ranking.when(
              loading: () => const HmSkeletonList(label: 'Loading ranking'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(squadRankingProvider),
              ),
              data: (r) {
                final items = [
                  for (final i in (r['items'] as List? ?? const []))
                    if (i is Map) i,
                ];
                if (items.isEmpty) {
                  return Text(
                    (r['examCode'] as String? ?? '').isEmpty
                        ? 'Choose your main exam to see the ranking.'
                        : 'No study hours logged by ${_examName(r['examCode'])} squads this week yet. Start a focus session to put your squad on the board.',
                    style: text.bodyLarge?.copyWith(color: p.textMuted),
                  );
                }
                return HmCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: i < 3 ? p.primary : p.surface,
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: i < 3 ? p.onPrimary : null,
                              ),
                            ),
                          ),
                          title: Text(
                            '${items[i]['name']}${items[i]['mine'] == true ? ' (yours)' : ''}',
                            style: TextStyle(
                              fontWeight: items[i]['mine'] == true
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                            ),
                          ),
                          subtitle: items[i]['district'] == null
                              ? null
                              : Text('${items[i]['district']}'),
                          trailing: Text(
                            _hours(items[i]['weekFocusMinutes']),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      Text(
                        'Counts only hours members chose to share.',
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                      if (widget.onOpenRankings != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const Key('squads-open-rankings'),
                            onPressed: widget.onOpenRankings,
                            icon: const Icon(Icons.leaderboard_outlined),
                            label: const Text('See people rankings'),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _hours(Object? minutes) {
  final m = minutes is int ? minutes : 0;
  return m < 60 ? '${m}m' : '${m ~/ 60}h ${m % 60}m';
}

class _SquadCard extends StatelessWidget {
  const _SquadCard({required this.s, this.action, this.onTap});
  final Map<String, dynamic> s;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: HmCard(
        key: Key('squad-${s['id']}'),
        onTap: onTap,
        semanticLabel: '${s['name']}, ${s['memberCount']} members',
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: p.primary.withValues(alpha: 0.15),
              child: Text(
                '${s['name']}'.isEmpty ? '?' : '${s['name']}'[0].toUpperCase(),
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: HmSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s['name']}',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    [
                      _examName(s['examCode']),
                      if (s['district'] != null) '${s['district']}',
                      '${s['memberCount']}/${s['capacity']} members',
                      if (s['language'] == 'ta') 'Tamil',
                    ].join(' · '),
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                  if (s['nearby'] == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: HmTag(
                        label: 'Near you',
                        dense: true,
                        color: p.primary,
                        textColor: p.onPrimary,
                      ),
                    ),
                ],
              ),
            ),
            if (action != null)
              Text(
                action!,
                style: text.labelLarge?.copyWith(
                  color: p.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();
  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Join with a code'),
    content: TextField(
      key: const Key('squad-code'),
      controller: _c,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(hintText: '8-letter invite code'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('squad-code-join'),
        onPressed: () {
          final v = _c.text.trim().toUpperCase();
          if (v.length >= 6) Navigator.pop(context, v);
        },
        child: const Text('Join'),
      ),
    ],
  );
}

/// Bottom sheet listing the 38 districts with a search box.
class DistrictPicker extends StatefulWidget {
  const DistrictPicker({super.key});
  @override
  State<DistrictPicker> createState() => _DistrictPickerState();
}

class _DistrictPickerState extends State<DistrictPicker> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = [
      for (final d in tnDistricts)
        if (d.toLowerCase().contains(_q.toLowerCase())) d,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: TextField(
              key: const Key('district-search'),
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Your district',
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final d in list)
                  ListTile(
                    key: Key('district-$d'),
                    title: Text(d),
                    onTap: () => Navigator.pop(context, d),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Start a squad: name, exam, district, language, open or invite only.
class CreateSquadScreen extends ConsumerStatefulWidget {
  const CreateSquadScreen({super.key});
  @override
  ConsumerState<CreateSquadScreen> createState() => _CreateSquadScreenState();
}

class _CreateSquadScreenState extends ConsumerState<CreateSquadScreen> {
  final _name = TextEditingController();
  final _about = TextEditingController();
  String _exam = 'tnpsc-group-4';
  String? _district;
  String _language = 'en';
  bool _open = true;
  bool _busy = false;
  String? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final api = ref.read(hmApiProvider);
    try {
      final exams = await api.getMyExams();
      final d = await api.myDistrict();
      if (!mounted) return;
      setState(() {
        if (exams.mainCode != null) _exam = exams.mainCode!;
        _district = d;
        _loaded = true;
      });
    } on Object {
      if (mounted) setState(() => _loaded = true);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 3 || name.length > 40) {
      setState(() => _error = 'Give the squad a name of 3 to 40 letters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final s = await ref
          .read(hmApiProvider)
          .createSquad(
            name: name,
            description: _about.text.trim(),
            examCode: _exam,
            district: _district,
            language: _language,
            isOpen: _open,
          );
      if (mounted) Navigator.pop(context, '${s['id']}');
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Start a squad'),
      ),
      body: !_loaded
          ? const HmLoadingView()
          : ListView(
              padding: const EdgeInsets.all(HmSpace.lg),
              children: [
                TextField(
                  key: const Key('squad-name'),
                  controller: _name,
                  maxLength: 40,
                  decoration: const InputDecoration(labelText: 'Squad name'),
                ),
                TextField(
                  controller: _about,
                  maxLength: 300,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'What is it about? (optional)',
                    hintText: 'Daily mocks at 6 am',
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _exam,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Exam'),
                  // Plan v2: any exam in the catalogue; mine stays selected even before the list loads.
                  items: [
                    for (final code in {
                      _exam,
                      ...?ref.watch(tracksProvider).value?.map((t) => t.code),
                    })
                      DropdownMenuItem(
                        value: code,
                        child: Text(examName(code)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _exam = v ?? _exam),
                ),
                const SizedBox(height: HmSpace.md),
                DropdownButtonFormField<String?>(
                  initialValue: _district,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'District'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Anywhere in Tamil Nadu'),
                    ),
                    for (final d in tnDistricts)
                      DropdownMenuItem<String?>(value: d, child: Text(d)),
                  ],
                  onChanged: (v) => setState(() => _district = v),
                ),
                const SizedBox(height: HmSpace.md),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ta', label: Text('தமிழ்')),
                  ],
                  selected: {_language},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _language = s.first),
                ),
                SwitchListTile(
                  key: const Key('squad-open'),
                  contentPadding: EdgeInsets.zero,
                  value: _open,
                  title: const Text('Anyone can join'),
                  subtitle: Text(
                    _open
                        ? 'It shows up in Find a squad.'
                        : 'Only people with the invite code can join.',
                  ),
                  onChanged: (v) => setState(() => _open = v),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: HmSpace.sm),
                    child: Text(_error!, style: TextStyle(color: p.error)),
                  ),
                HmPrimaryButton(
                  key: const Key('squad-create-save'),
                  label: 'Start squad',
                  busy: _busy,
                  onPressed: _busy ? null : _save,
                ),
              ],
            ),
    );
  }
}

/// One squad: Chat, Members (studying now, weekly hours, nudge) and About (invite, privacy, leave).
class SquadRoomScreen extends ConsumerStatefulWidget {
  const SquadRoomScreen({
    super.key,
    required this.id,
    required this.onLeft,
    this.onOpenRankings,
  });
  final String id;
  final VoidCallback onLeft;

  /// Opens this squad's study-hours board. Hidden when null.
  final ValueChanged<String>? onOpenRankings;

  @override
  ConsumerState<SquadRoomScreen> createState() => _SquadRoomScreenState();
}

class _SquadRoomScreenState extends ConsumerState<SquadRoomScreen> {
  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final d = ref.watch(squadDetailProvider(widget.id));
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          title: Text(
            d.whenOrNull(data: (m) => '${(m['squad'] as Map)['name']}') ??
                'Squad',
          ),
          actions: [
            IconButton(
              key: const Key('squad-rooms'),
              tooltip: 'Study rooms',
              icon: const Icon(Icons.videocam_outlined),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => RoomsScreen(
                    squadId: widget.id,
                    squadName: d.whenOrNull(
                      data: (m) => '${(m['squad'] as Map)['name']}',
                    ),
                  ),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(key: Key('tab-chat'), text: 'Chat'),
              Tab(key: Key('tab-members'), text: 'Members'),
              Tab(key: Key('tab-about'), text: 'About'),
            ],
          ),
        ),
        body: d.when(
          loading: () => const HmLoadingView(),
          error: (e, _) => HmErrorView(
            message: messageOf(e),
            onRetry: () => ref.invalidate(squadDetailProvider(widget.id)),
          ),
          data: (m) => TabBarView(
            children: [
              SquadChat(squadId: widget.id),
              _Members(
                id: widget.id,
                detail: m,
                onOpenRankings: widget.onOpenRankings,
              ),
              _About(id: widget.id, detail: m, onLeft: widget.onLeft),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chat with short polling while open. Server keeps order and hides moderated messages.
class SquadChat extends ConsumerStatefulWidget {
  const SquadChat({
    super.key,
    required this.squadId,
    this.pollEvery = const Duration(seconds: 4),
  });
  final String squadId;
  final Duration pollEvery;

  @override
  ConsumerState<SquadChat> createState() => _SquadChatState();
}

class _SquadChatState extends ConsumerState<SquadChat> {
  final _messages = <Map<String, dynamic>>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(widget.pollEvery, (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = await ref.read(hmApiProvider).squadMessages(widget.squadId);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(rows);
        _loading = false;
        _error = null;
      });
      _toBottom();
      unawaited(markChatRead(ref, widget.squadId));
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = messageOf(e);
        });
      }
    }
  }

  Future<void> _poll() async {
    if (_loading || !mounted) return;
    final last = _messages.isEmpty ? null : '${_messages.last['createdAt']}';
    try {
      final rows = await ref
          .read(hmApiProvider)
          .squadMessages(widget.squadId, after: last);
      if (!mounted || rows.isEmpty) return;
      final known = {for (final m in _messages) m['id']};
      setState(
        () => _messages.addAll(rows.where((r) => !known.contains(r['id']))),
      );
      _toBottom();
      unawaited(markChatRead(ref, widget.squadId));
    } on Object {
      // Try again on the next tick; the chat keeps what it has.
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final m = await ref
          .read(hmApiProvider)
          .postSquadMessage(widget.squadId, body);
      _input.clear();
      if (mounted) {
        setState(() {
          if (!_messages.any((x) => x['id'] == m['id'])) _messages.add(m);
        });
      }
      _toBottom();
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _report(Map<String, dynamic> m) async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Why are you reporting this?')),
            for (final r in const [
              ('harassment', 'Bullying or insults'),
              ('hate', 'Hate against a community'),
              ('spam', 'Spam or ads'),
              ('cheating', 'Sharing answers during a test'),
              ('self_harm', 'Someone may be at risk'),
              ('other', 'Something else'),
            ])
              ListTile(
                key: Key('report-${r.$1}'),
                title: Text(r.$2),
                onTap: () => Navigator.pop(c, r.$1),
              ),
          ],
        ),
      ),
    );
    if (reason == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(hmApiProvider).reportSquadMessage('${m['id']}', reason);
      messenger.showSnackBar(
        const SnackBar(content: Text('Thanks. A moderator will look at it.')),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageOf(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    if (_loading) return const HmLoadingView();
    if (_error != null && _messages.isEmpty) {
      return HmErrorView(message: _error!, onRetry: _load);
    }
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? const HmEmptyView(
                  title: 'Say hello',
                  message:
                      'Be kind and keep it about studying. No phone numbers or links.',
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(HmSpace.md),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final m = _messages[i];
                    final mine = m['mine'] == true;
                    final hidden = m['hidden'] == true;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: mine || hidden ? null : () => _report(m),
                        child: Container(
                          key: Key('msg-${m['id']}'),
                          constraints: const BoxConstraints(maxWidth: 420),
                          margin: const EdgeInsets.only(bottom: HmSpace.xs),
                          padding: const EdgeInsets.symmetric(
                            horizontal: HmSpace.md,
                            vertical: HmSpace.sm,
                          ),
                          decoration: BoxDecoration(
                            color: mine
                                ? p.primary.withValues(alpha: 0.16)
                                : p.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: p.outline.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!mine)
                                Text(
                                  '${m['displayName']}',
                                  style: text.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: p.primary,
                                  ),
                                ),
                              Text(
                                hidden
                                    ? 'Removed by a moderator'
                                    : '${m['body']}',
                                style: text.bodyLarge?.copyWith(
                                  fontStyle: hidden ? FontStyle.italic : null,
                                  color: hidden ? p.textMuted : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(HmSpace.sm),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('chat-input'),
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    buildCounter:
                        (
                          _, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => null,
                    decoration: const InputDecoration(
                      hintText: 'Message your squad',
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: HmSpace.xs),
                IconButton.filled(
                  key: const Key('chat-send'),
                  tooltip: 'Send',
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: HmSpace.xs),
          child: Text(
            'Long-press a message to report it.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
        ),
      ],
    );
  }
}

class _Members extends ConsumerWidget {
  const _Members({required this.id, required this.detail, this.onOpenRankings});
  final String id;
  final Map<String, dynamic> detail;
  final ValueChanged<String>? onOpenRankings;

  Future<void> _nudge(
    BuildContext context,
    WidgetRef ref,
    Map<dynamic, dynamic> m,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(hmApiProvider).nudgeSquadMate(id, '${m['userId']}');
      messenger.showSnackBar(
        SnackBar(content: Text('Nudge sent to ${m['displayName']}.')),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final members = [
      for (final m in (detail['members'] as List? ?? const []))
        if (m is Map) m,
    ];
    final now = members.where((m) => m['studyingNow'] == true).length;
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(squadDetailProvider(id)),
      child: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          HmCard(
            child: Row(
              children: [
                Icon(Icons.local_fire_department_rounded, color: p.primary),
                const SizedBox(width: HmSpace.sm),
                Expanded(
                  child: Text(
                    now == 0
                        ? 'Nobody is studying right now.'
                        : '$now studying right now',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (onOpenRankings != null)
                  TextButton(
                    key: const Key('squad-open-rankings'),
                    onPressed: () => onOpenRankings!(id),
                    child: const Text('Rankings'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.md),
          for (final m in members)
            ListTile(
              key: Key('member-${m['userId']}'),
              contentPadding: EdgeInsets.zero,
              leading: Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: p.primary.withValues(alpha: 0.15),
                    child: Text(
                      '${m['displayName']}'.isEmpty
                          ? '?'
                          : '${m['displayName']}'[0].toUpperCase(),
                    ),
                  ),
                  if (m['studyingNow'] == true)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: p.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.background, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                '${m['displayName']}${m['isMe'] == true ? ' (you)' : ''}${m['role'] == 'captain' ? ' · Captain' : ''}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                m['studyingNow'] == true
                    ? 'Studying ${m['studyingSubject'] ?? ''} now'
                    : m['weekFocusMinutes'] == null
                    ? 'Keeps study time private'
                    : 'This week: ${_hours(m['weekFocusMinutes'])}',
              ),
              trailing: m['isMe'] == true || m['studyingNow'] == true
                  ? null
                  : IconButton(
                      key: Key('nudge-${m['userId']}'),
                      tooltip: 'Wake-up nudge',
                      icon: const Icon(Icons.alarm_add_rounded),
                      onPressed: () => _nudge(context, ref, m),
                    ),
            ),
        ],
      ),
    );
  }
}

class _About extends ConsumerWidget {
  const _About({required this.id, required this.detail, required this.onLeft});
  final String id;
  final Map<String, dynamic> detail;
  final VoidCallback onLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final s = (detail['squad'] as Map).cast<String, dynamic>();
    final show = detail['myShowStudying'] == true;
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        if ('${s['description']}'.isNotEmpty) ...[
          Text('${s['description']}', style: text.bodyLarge),
          const SizedBox(height: HmSpace.md),
        ],
        Text(
          [
            _examName(s['examCode']),
            if (s['district'] != null) '${s['district']}',
            '${s['memberCount']}/${s['capacity']} members',
            s['isOpen'] == true ? 'Anyone can join' : 'Invite only',
          ].join(' · '),
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.lg),
        HmCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invite code', style: text.labelLarge),
                    SelectableText(
                      '${s['inviteCode'] ?? ''}',
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('squad-share'),
                tooltip: 'Share invite',
                icon: const Icon(Icons.share_rounded),
                onPressed: () => ref
                    .read(shareServiceProvider)
                    .shareText(
                      'Join my HeyMey squad "${s['name']}". Open HeyMey, go to Squads, tap the key icon and enter ${s['inviteCode']}.',
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HmSpace.md),
        SwitchListTile(
          key: const Key('squad-privacy'),
          contentPadding: EdgeInsets.zero,
          value: show,
          title: const Text('Show when I am studying'),
          subtitle: const Text(
            'Squad mates see "studying now" and your weekly hours. Turn off to keep them private.',
          ),
          onChanged: (v) async {
            await ref.read(hmApiProvider).setSquadPrivacy(id, v);
            ref.invalidate(squadDetailProvider(id));
          },
        ),
        const SizedBox(height: HmSpace.lg),
        HmSecondaryButton(
          key: const Key('squad-leave'),
          label: 'Leave squad',
          icon: Icons.logout_rounded,
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Leave this squad?'),
                content: const Text('You can join again later if it has room.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Stay'),
                  ),
                  FilledButton(
                    key: const Key('squad-leave-confirm'),
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Leave'),
                  ),
                ],
              ),
            );
            if (ok != true) return;
            await ref.read(hmApiProvider).leaveSquad(id);
            ref.invalidate(mySquadsProvider);
            onLeft();
          },
        ),
      ],
    );
  }
}
