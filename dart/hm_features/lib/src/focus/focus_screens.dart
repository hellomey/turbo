// Study Timer (BOLT-0134): focus sessions with Pomodoro or stopwatch, app blocking on Android, subject stats,
// a daily planner, exam countdowns, and squad accountability.
import 'dart:async';
import '../tracks/application/tracks_provider.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../common/ports.dart';
import '../feed/presentation/share_with_mates.dart';
import 'focus_blocker.dart';
import 'focus_engine.dart';

/// TNPSC subjects offered first; any subject can be typed.
const focusSubjects = [
  'General Studies',
  'Polity',
  'History',
  'Geography',
  'Economy',
  'Science',
  'Aptitude',
  'Tamil',
  'English',
  'Current Affairs',
];

final focusStatsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, unit) => ref.watch(hmApiProvider).focusStats(unit),
    );

final currentFocusProvider = FutureProvider.autoDispose<Map<String, dynamic>?>(
  (ref) => ref.watch(hmApiProvider).currentFocus(),
);

final focusTasksProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String?>(
      (ref, day) => ref.watch(hmApiProvider).focusTasks(day: day),
    );

int _int(Object? v) => v is int ? v : 0;

/// Study Timer home: exam countdown, today's progress, start a session, today's plan, links to stats and squads.
class FocusHome extends ConsumerStatefulWidget {
  const FocusHome({
    super.key,
    required this.onStartSession,
    required this.onResume,
    required this.onOpenStats,
    required this.onOpenPlanner,
    required this.onOpenSquads,
    required this.onOpenAllowedApps,
  });

  final void Function(Map<String, dynamic> session, bool blockApps)
  onStartSession;
  final void Function(Map<String, dynamic> session) onResume;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenPlanner;
  final VoidCallback onOpenSquads;
  final VoidCallback onOpenAllowedApps;

  @override
  ConsumerState<FocusHome> createState() => _FocusHomeState();
}

class _FocusHomeState extends ConsumerState<FocusHome> {
  String _subject = focusSubjects[1];
  String _mode = 'pomodoro';
  int _minutes = 50;
  bool _busy = false;

  void _refresh() {
    ref.invalidate(focusStatsProvider('day'));
    ref.invalidate(currentFocusProvider);
    ref.invalidate(focusTasksProvider(null));
  }

  Future<void> _customSubject() async {
    final s = await showDialog<String>(
      context: context,
      builder: (_) => const _TextPrompt(
        title: 'Subject',
        hint: 'For example: Indian National Movement',
      ),
    );
    if (s != null && s.trim().length >= 2) setState(() => _subject = s.trim());
  }

  /// Checks Android permissions for blocking, explaining each one first. True when blocking can run.
  Future<bool> _ensureBlocking() async {
    final blocker = ref.read(focusBlockerProvider);
    if (!blocker.isSupported) return false;
    if (!await blocker.hasUsageAccess()) {
      final go = await _explain(
        'Allow Usage Access',
        'To keep other apps closed, HeyMey needs to see which app is open. Turn on Usage Access for HeyMey, then come back.',
      );
      if (go) await blocker.openUsageAccess();
      return false;
    }
    if (!await blocker.canDrawOverlays()) {
      final go = await _explain(
        'Allow display over other apps',
        'HeyMey uses this to bring you back to your session when another app opens. Turn it on for HeyMey, then come back.',
      );
      if (go) await blocker.openOverlaySettings();
      return false;
    }
    return true;
  }

  Future<bool> _explain(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Open settings'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _start() async {
    if (_busy) return;
    final prefs = ref.read(focusPrefsProvider).value ?? FocusPrefs.empty;
    final block = prefs.blockApps && ref.read(focusBlockerProvider).isSupported;
    if (block && !await _ensureBlocking()) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final s = await ref
          .read(hmApiProvider)
          .startFocus(subject: _subject, mode: _mode, plannedMinutes: _minutes);
      if (!mounted) return;
      widget.onStartSession(s, block);
      _refresh();
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageOf(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final today = ref.watch(focusStatsProvider('day'));
    final current = ref.watch(currentFocusProvider);
    final tasks = ref.watch(focusTasksProvider(null));
    final prefs = ref.watch(focusPrefsProvider).value ?? FocusPrefs.empty;
    final blocker = ref.watch(focusBlockerProvider);
    final s = today.value;
    final todaySec = _int(s?['todaySeconds']);
    final goal = _int(s?['goalMinutes']) == 0 ? 120 : _int(s?['goalMinutes']);
    final exams = [
      for (final e in (s?['exams'] as List? ?? const []))
        if (e is Map && e['daysLeft'] is int && (e['daysLeft'] as int) >= 0) e,
    ];
    final running = current.value;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Study Timer'),
        actions: [
          IconButton(
            key: const Key('focus-stats'),
            tooltip: 'Stats',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: widget.onOpenStats,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            if (running != null)
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.md),
                child: HmCard(
                  key: const Key('focus-resume'),
                  highlighted: true,
                  onTap: () => widget.onResume(running),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_rounded),
                      const SizedBox(width: HmSpace.md),
                      Expanded(
                        child: Text(
                          'A ${running['subject']} session is running. Tap to go back to it.',
                          style: text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            HmBentoGrid(
              children: [
                HmBentoTile(
                  span: 2,
                  eyebrow: 'Today',
                  child: Row(
                    children: [
                      HmRing(
                        key: const Key('focus-today-ring'),
                        value: (todaySec / (goal * 60)).clamp(0, 1).toDouble(),
                        size: 96,
                        semanticLabel:
                            'Today ${hoursText(todaySec)} of $goal minutes goal',
                        center: Text(
                          hoursText(todaySec),
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: HmSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              todaySec >= goal * 60
                                  ? 'Goal reached today'
                                  : 'Daily goal: ${hoursText(goal * 60)}',
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextButton(
                              key: const Key('focus-goal'),
                              onPressed: () async {
                                final m = await showDialog<int>(
                                  context: context,
                                  builder: (_) => _GoalDialog(initial: goal),
                                );
                                if (m == null) return;
                                await ref.read(hmApiProvider).setFocusGoal(m);
                                ref.invalidate(focusStatsProvider('day'));
                              },
                              child: const Text('Change goal'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                for (final e in exams.take(2))
                  HmBentoTile(
                    eyebrow:
                        '${examName(e['examCode'])}${e['isMain'] == true ? '' : ' (other)'}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'D-${e['daysLeft']}',
                          style: text.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text('Exam ${e['examDate']}', style: text.bodySmall),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('Start a focus session'),
            Wrap(
              spacing: HmSpace.xs,
              runSpacing: HmSpace.xs,
              children: [
                for (final sub in {...focusSubjects, _subject})
                  ChoiceChip(
                    key: Key('focus-subject-$sub'),
                    label: Text(sub),
                    selected: _subject == sub,
                    onSelected: (_) => setState(() => _subject = sub),
                  ),
                ActionChip(
                  key: const Key('focus-subject-other'),
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Other'),
                  onPressed: _customSubject,
                ),
              ],
            ),
            const SizedBox(height: HmSpace.md),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'pomodoro',
                  label: Text('Pomodoro 25/5'),
                  icon: Icon(Icons.local_fire_department_outlined),
                ),
                ButtonSegment(
                  value: 'stopwatch',
                  label: Text('Stopwatch'),
                  icon: Icon(Icons.timer_outlined),
                ),
              ],
              selected: {_mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: HmSpace.md),
            Text(
              'Focus time: ${hoursText(_minutes * 60)}',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            Slider(
              key: const Key('focus-minutes'),
              value: _minutes.toDouble(),
              min: 15,
              max: 240,
              divisions: 45,
              label: hoursText(_minutes * 60),
              onChanged: (v) => setState(() => _minutes = v.round()),
            ),
            if (blocker.isSupported)
              SwitchListTile(
                key: const Key('focus-block'),
                contentPadding: EdgeInsets.zero,
                value: prefs.blockApps,
                title: const Text('Block other apps'),
                subtitle: Text(
                  prefs.allowed.isEmpty
                      ? 'Only HeyMey, calls and Settings stay open.'
                      : '${prefs.allowed.length} study apps allowed.',
                ),
                secondary: IconButton(
                  key: const Key('focus-allowed-apps'),
                  tooltip: 'Allowed apps',
                  icon: const Icon(Icons.apps_rounded),
                  onPressed: widget.onOpenAllowedApps,
                ),
                onChanged: (v) => ref
                    .read(focusPrefsProvider.notifier)
                    .save(prefs.copyWith(blockApps: v)),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Text(
                  'Blocking other apps works in the Android app. Here, keep HeyMey open while you study.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
            HmPrimaryButton(
              key: const Key('focus-start'),
              label: 'Start focus',
              icon: Icons.play_arrow_rounded,
              busy: _busy,
              onPressed: _busy || running != null ? null : _start,
            ),
            const SizedBox(height: HmSpace.lg),
            HmSectionTitle(
              "Today's plan",
              trailing: TextButton(
                key: const Key('focus-open-planner'),
                onPressed: widget.onOpenPlanner,
                child: const Text('Open planner'),
              ),
            ),
            tasks.when(
              loading: () => const HmSkeletonList(label: 'Loading plan'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(focusTasksProvider(null)),
              ),
              data: (list) => list.isEmpty
                  ? Text(
                      'Nothing planned yet. Add topics in the planner.',
                      style: text.bodyLarge?.copyWith(color: p.textMuted),
                    )
                  : Column(
                      children: [
                        for (final t in list.take(5))
                          CheckboxListTile(
                            key: Key('home-task-${t['id']}'),
                            contentPadding: EdgeInsets.zero,
                            value: t['done'] == true,
                            title: Text('${t['title']}'),
                            subtitle: t['subject'] == null
                                ? null
                                : Text('${t['subject']}'),
                            onChanged: (v) async {
                              await ref
                                  .read(hmApiProvider)
                                  .updateFocusTask(
                                    '${t['id']}',
                                    done: v ?? false,
                                  );
                              ref.invalidate(focusTasksProvider(null));
                            },
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.md),
            HmSecondaryButton(
              key: const Key('focus-open-squads'),
              label: 'Study with your squad',
              icon: Icons.groups_rounded,
              onPressed: widget.onOpenSquads,
            ),
          ],
        ),
      ),
    );
  }
}

/// The running session: big timer, Pomodoro breaks, pause, and end. Starts and stops app blocking on Android.
class FocusRunScreen extends ConsumerStatefulWidget {
  const FocusRunScreen({
    super.key,
    required this.session,
    required this.blockApps,
    required this.onDone,
  });
  final Map<String, dynamic> session;
  final bool blockApps;
  final VoidCallback onDone;

  @override
  ConsumerState<FocusRunScreen> createState() => _FocusRunScreenState();
}

class _FocusRunScreenState extends ConsumerState<FocusRunScreen>
    with WidgetsBindingObserver {
  late final FocusEngine _engine;
  Timer? _timer;
  StreamSubscription<String>? _blockedSub;
  bool _finishing = false;
  bool _blocking = false;

  String get _id => '${widget.session['id']}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final started =
        DateTime.tryParse('${widget.session['startedAt']}') ?? DateTime.now();
    _engine = FocusEngine(
      mode: '${widget.session['mode']}',
      plannedMinutes: _int(widget.session['plannedMinutes']),
      startedAt: started,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _startBlocking();
  }

  Future<void> _startBlocking() async {
    if (!widget.blockApps) return;
    final blocker = ref.read(focusBlockerProvider);
    final prefs = ref.read(focusPrefsProvider).value ?? FocusPrefs.empty;
    final started =
        DateTime.tryParse('${widget.session['startedAt']}') ?? DateTime.now();
    // Planned focus plus Pomodoro breaks, so blocking covers the whole session.
    final breaks = _engine.mode == 'pomodoro'
        ? (_engine.plannedMinutes ~/ 25) * 5
        : 0;
    final ends = started.add(
      Duration(minutes: _engine.plannedMinutes + breaks + 1),
    );
    _blocking = await blocker.start(
      allowed: prefs.allowed,
      endsAt: ends,
      subject: '${widget.session['subject']}',
    );
    _blockedSub = blocker.blocked.listen((label) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$label is closed during focus. Back to ${widget.session['subject']}!',
          ),
        ),
      );
    });
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app while focusing counts as an interruption (it is not time taken away).
    if (state == AppLifecycleState.paused &&
        _engine.phase == FocusPhase.focus) {
      _engine.interruptions++;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _blockedSub?.cancel();
    if (_blocking) ref.read(focusBlockerProvider).stop();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final done = _engine.tick(DateTime.now());
    setState(() {});
    if (done) _finish(completed: true);
  }

  Future<void> _finish({required bool completed}) async {
    if (_finishing) return;
    _finishing = true;
    final now = DateTime.now();
    _engine.end(now);
    _timer?.cancel();
    if (_blocking) {
      await ref.read(focusBlockerProvider).stop();
      _blocking = false;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref
          .read(hmApiProvider)
          .finishFocus(
            _id,
            focusSeconds: _engine.focusSeconds(now),
            breakSeconds: _engine.breakSeconds(now),
            interruptions: _engine.interruptions,
            completed: completed,
          );
      ref.invalidate(focusStatsProvider('day'));
      ref.invalidate(currentFocusProvider);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(completed ? 'Session done!' : 'Session saved'),
          content: Text(
            '${hoursText(_int(r['focusSeconds']))} of ${r['subject']} logged'
            '${_int(r['breakSeconds']) > 0 ? ', ${hoursText(_int(r['breakSeconds']))} of breaks' : ''}.',
          ),
          actions: [
            if (_int(r['focusSeconds']) >= 60)
              ShareWithMatesButton(
                kind: 'study_log',
                body:
                    'Studied ${minutesWords(_int(r['focusSeconds']))} of '
                    '${r['subject']}',
              ),
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Nice'),
            ),
          ],
        ),
      );
      widget.onDone();
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageOf(e))));
      _finishing = false;
      widget.onDone();
    }
  }

  Future<void> _confirmEnd() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('End this session?'),
        content: const Text('The time you studied so far is saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            key: const Key('focus-end-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('End'),
          ),
        ],
      ),
    );
    if (ok == true) await _finish(completed: false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final phase = _engine.phase;
    final focus = _engine.focusSeconds(now);
    final progress =
        (_engine.plannedSeconds == 0 ? 0 : focus / _engine.plannedSeconds)
            .clamp(0, 1)
            .toDouble();
    final label = switch (phase) {
      FocusPhase.focus => 'Focus',
      FocusPhase.breakTime => 'Break',
      FocusPhase.paused => 'Paused',
      FocusPhase.done => 'Done',
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmEnd();
      },
      child: Scaffold(
        backgroundColor: phase == FocusPhase.breakTime
            ? p.success.withValues(alpha: 0.12)
            : p.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text('${widget.session['subject']}'),
          leading: IconButton(
            key: const Key('focus-close'),
            tooltip: 'End session',
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmEnd,
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(HmSpace.lg),
                child: Column(
                  children: [
                    const Spacer(),
                    HmTag(
                      label: label,
                      color: p.primary,
                      textColor: p.onPrimary,
                    ),
                    const SizedBox(height: HmSpace.lg),
                    HmRing(
                      value: progress,
                      size: 260,
                      stroke: 16,
                      semanticLabel:
                          '$label, ${clockText(_engine.remaining(now))} left',
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            phase == FocusPhase.paused
                                ? clockText(focus)
                                : clockText(_engine.remaining(now)),
                            key: const Key('focus-clock'),
                            style: text.displaySmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '${hoursText(focus)} of ${hoursText(_engine.plannedSeconds)}',
                            style: text.bodyMedium?.copyWith(
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: HmSpace.lg),
                    if (_blocking)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_rounded, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Other apps are blocked',
                            style: text.bodyMedium,
                          ),
                        ],
                      )
                    else if (widget.blockApps)
                      Text(
                        'Blocking could not start. Check the permissions in Settings.',
                        style: text.bodySmall?.copyWith(color: p.error),
                      ),
                    const Spacer(),
                    if (phase == FocusPhase.breakTime)
                      HmSecondaryButton(
                        key: const Key('focus-skip-break'),
                        label: 'Skip break',
                        onPressed: () =>
                            setState(() => _engine.skipBreak(DateTime.now())),
                      ),
                    const SizedBox(height: HmSpace.sm),
                    Row(
                      children: [
                        Expanded(
                          child: HmSecondaryButton(
                            key: const Key('focus-pause'),
                            label: phase == FocusPhase.paused
                                ? 'Resume'
                                : 'Pause',
                            icon: phase == FocusPhase.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            onPressed: phase == FocusPhase.done
                                ? null
                                : () => setState(() {
                                    final t = DateTime.now();
                                    phase == FocusPhase.paused
                                        ? _engine.resume(t)
                                        : _engine.pause(t);
                                  }),
                          ),
                        ),
                        const SizedBox(width: HmSpace.sm),
                        Expanded(
                          child: HmPrimaryButton(
                            key: const Key('focus-done'),
                            label: 'Done',
                            icon: Icons.check_rounded,
                            onPressed: _finishing
                                ? null
                                : () => _finish(
                                    completed:
                                        focus >= _engine.plannedSeconds * 0.8,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stats: day, week or month. Total, breaks, sessions, subject bars and a bar per day.
class FocusStatsScreen extends ConsumerStatefulWidget {
  const FocusStatsScreen({super.key});
  @override
  ConsumerState<FocusStatsScreen> createState() => _FocusStatsScreenState();
}

class _FocusStatsScreenState extends ConsumerState<FocusStatsScreen> {
  String _unit = 'week';

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(focusStatsProvider(_unit));
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Study stats'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'day', label: Text('Today')),
              ButtonSegment(value: 'week', label: Text('This week')),
              ButtonSegment(value: 'month', label: Text('This month')),
            ],
            selected: {_unit},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _unit = s.first),
          ),
          const SizedBox(height: HmSpace.lg),
          stats.when(
            loading: () => const HmSkeletonList(label: 'Loading stats'),
            error: (e, _) => HmErrorView(
              message: messageOf(e),
              onRetry: () => ref.invalidate(focusStatsProvider(_unit)),
            ),
            data: (s) {
              final subjects = [
                for (final x in (s['subjects'] as List? ?? const []))
                  if (x is Map) x,
              ];
              final days = [
                for (final x in (s['days'] as List? ?? const []))
                  if (x is Map) x,
              ];
              final maxSub = subjects.fold<int>(
                1,
                (a, b) =>
                    _int(b['focusSeconds']) > a ? _int(b['focusSeconds']) : a,
              );
              final maxDay = days.fold<int>(
                1,
                (a, b) =>
                    _int(b['focusSeconds']) > a ? _int(b['focusSeconds']) : a,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HmBentoGrid(
                    children: [
                      HmBentoTile(
                        eyebrow: 'Studied',
                        child: HmStat(
                          value: hoursText(_int(s['focusSeconds'])),
                          label: 'focus time',
                        ),
                      ),
                      HmBentoTile(
                        eyebrow: 'Breaks',
                        child: HmStat(
                          value: hoursText(_int(s['breakSeconds'])),
                          label: 'break time',
                        ),
                      ),
                      HmBentoTile(
                        eyebrow: 'Sessions',
                        child: HmStat(
                          value: '${s['sessions']}',
                          label: '${s['completed']} finished',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: HmSpace.lg),
                  const HmSectionTitle('By subject'),
                  if (subjects.isEmpty)
                    Text(
                      'No sessions yet. Start one from the Study Timer.',
                      style: text.bodyLarge?.copyWith(color: p.textMuted),
                    )
                  else
                    for (final x in subjects)
                      Padding(
                        padding: const EdgeInsets.only(bottom: HmSpace.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${x['subject']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(hoursText(_int(x['focusSeconds']))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            HmProgressBar(
                              value: _int(x['focusSeconds']) / maxSub,
                              semanticLabel:
                                  '${x['subject']} ${hoursText(_int(x['focusSeconds']))}',
                              height: 12,
                            ),
                          ],
                        ),
                      ),
                  if (_unit != 'day') ...[
                    const SizedBox(height: HmSpace.lg),
                    const HmSectionTitle('By day'),
                    SizedBox(
                      height: 160,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final d in days)
                            Expanded(
                              child: Tooltip(
                                message:
                                    '${d['day']}: ${hoursText(_int(d['focusSeconds']))}',
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      height:
                                          120 *
                                          _int(d['focusSeconds']) /
                                          maxDay,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: _unit == 'week' ? 6 : 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    if (_unit == 'week')
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          const [
                                            'Mon',
                                            'Tue',
                                            'Wed',
                                            'Thu',
                                            'Fri',
                                            'Sat',
                                            'Sun',
                                          ][days.indexOf(d) % 7],
                                          style: text.bodySmall,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Daily planner: tasks for a day, with day-by-day navigation.
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});
  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  DateTime _day = DateTime.now().toUtc().add(
    const Duration(hours: 5, minutes: 30),
  );
  final _title = TextEditingController();
  String? _subject;

  String get _key => _day.toIso8601String().substring(0, 10);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final t = _title.text.trim();
    if (t.length < 2) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .addFocusTask(title: t, subject: _subject, day: _key);
      _title.clear();
      ref.invalidate(focusTasksProvider(_key));
      ref.invalidate(focusTasksProvider(null));
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageOf(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final tasks = ref.watch(focusTasksProvider(_key));
    final list = tasks.value ?? const <Map<String, dynamic>>[];
    final done = list.where((t) => t['done'] == true).length;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Planner'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
            child: Row(
              children: [
                IconButton(
                  key: const Key('planner-prev'),
                  tooltip: 'Previous day',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(
                    () => _day = _day.subtract(const Duration(days: 1)),
                  ),
                ),
                Expanded(
                  child: Text(
                    _key,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('planner-next'),
                  tooltip: 'Next day',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () =>
                      setState(() => _day = _day.add(const Duration(days: 1))),
                ),
              ],
            ),
          ),
          if (list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
              child: HmProgressBar(
                value: done / list.length,
                semanticLabel: '$done of ${list.length} done',
              ),
            ),
          Expanded(
            child: tasks.when(
              loading: () => const HmLoadingView(),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(focusTasksProvider(_key)),
              ),
              data: (items) => items.isEmpty
                  ? const HmEmptyView(
                      title: 'Plan your day',
                      message:
                          'Add the topics you want to finish. Tick them off as you go.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(HmSpace.md),
                      children: [
                        for (final t in items)
                          Dismissible(
                            key: Key('task-${t['id']}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: HmSpace.lg),
                              color: p.error.withValues(alpha: 0.2),
                              child: const Icon(Icons.delete_outline_rounded),
                            ),
                            onDismissed: (_) async {
                              await ref
                                  .read(hmApiProvider)
                                  .deleteFocusTask('${t['id']}');
                              ref.invalidate(focusTasksProvider(_key));
                              ref.invalidate(focusTasksProvider(null));
                            },
                            child: CheckboxListTile(
                              value: t['done'] == true,
                              title: Text(
                                '${t['title']}',
                                style: TextStyle(
                                  decoration: t['done'] == true
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: t['subject'] == null
                                  ? null
                                  : Text('${t['subject']}'),
                              onChanged: (v) async {
                                await ref
                                    .read(hmApiProvider)
                                    .updateFocusTask(
                                      '${t['id']}',
                                      done: v ?? false,
                                    );
                                ref.invalidate(focusTasksProvider(_key));
                                ref.invalidate(focusTasksProvider(null));
                              },
                            ),
                          ),
                        Text(
                          'Swipe left to delete.',
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(HmSpace.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final s in focusSubjects)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _subject == s,
                              onSelected: (v) =>
                                  setState(() => _subject = v ? s : null),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: HmSpace.xs),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('planner-input'),
                          controller: _title,
                          decoration: const InputDecoration(
                            hintText: 'Add a topic or task',
                          ),
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      const SizedBox(width: HmSpace.xs),
                      IconButton.filled(
                        key: const Key('planner-add'),
                        tooltip: 'Add',
                        onPressed: _add,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Android: choose study apps that stay open during focus (notes, dictionary, classroom).
class AllowedAppsScreen extends ConsumerStatefulWidget {
  const AllowedAppsScreen({super.key});
  @override
  ConsumerState<AllowedAppsScreen> createState() => _AllowedAppsScreenState();
}

class _AllowedAppsScreenState extends ConsumerState<AllowedAppsScreen> {
  List<InstalledApp>? _apps;
  String _q = '';

  @override
  void initState() {
    super.initState();
    ref.read(focusBlockerProvider).installedApps().then((a) {
      if (mounted) setState(() => _apps = a);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final prefs = ref.watch(focusPrefsProvider).value ?? FocusPrefs.empty;
    final apps = _apps;
    final shown = [
      for (final a in apps ?? const <InstalledApp>[])
        if (a.label.toLowerCase().contains(_q.toLowerCase())) a,
    ];
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Allowed during focus'),
      ),
      body: !ref.read(focusBlockerProvider).isSupported
          ? const HmEmptyView(
              title: 'Android only',
              message: 'App blocking works in the Android app.',
            )
          : apps == null
          ? const HmLoadingView()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(HmSpace.md),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search apps',
                    ),
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: HmSpace.lg),
                  child: Text(
                    'HeyMey, calls, your home screen and Settings are always allowed. The list stays on this phone.',
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final a in shown)
                        CheckboxListTile(
                          key: Key('allow-${a.package}'),
                          value: prefs.allowed.contains(a.package),
                          title: Text(a.label),
                          subtitle: Text(
                            a.package,
                            style: const TextStyle(fontSize: 11),
                          ),
                          onChanged: (v) {
                            final next = {...prefs.allowed};
                            v == true
                                ? next.add(a.package)
                                : next.remove(a.package);
                            ref
                                .read(focusPrefsProvider.notifier)
                                .save(prefs.copyWith(allowed: next.toList()));
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _TextPrompt extends StatefulWidget {
  const _TextPrompt({required this.title, required this.hint});
  final String title;
  final String hint;
  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLength: 40,
      decoration: InputDecoration(hintText: widget.hint),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('OK'),
      ),
    ],
  );
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.initial});
  final int initial;
  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late double _v = widget.initial.clamp(15, 720).toDouble();
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Daily study goal'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hoursText(_v.round() * 60),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Slider(
          value: _v,
          min: 15,
          max: 720,
          divisions: 47,
          onChanged: (v) => setState(() => _v = v),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _v.round()),
        child: const Text('Save'),
      ),
    ],
  );
}
