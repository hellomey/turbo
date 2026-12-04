import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../practice/application/practice_providers.dart';
import '../../store/application/cosmetics_controller.dart';
import '../../practice/domain/practice_models.dart';
import '../../practice/domain/study_rules.dart';
import '../../tracks/presentation/choose_exam_prompt.dart';
import '../application/study_providers.dart';
import '../domain/study_map_view.dart';
import '../domain/subject_groups.dart';
import 'group_progress_strip.dart';
import 'lamp_path.dart';

/// The Study Map (§10.6): a winding lamp path with a subject filter and a floating lamp count
/// (design/ui/06, BOLT-0117), or a static list in Lite Mode (§10.8).
class StudyMapBody extends StatefulWidget {
  const StudyMapBody({
    super.key,
    required this.map,
    this.onOpenTopic,
    this.lite = false,
    this.header,
  });

  final StudyMapView map;
  final ValueChanged<TopicView>? onOpenTopic;
  final bool lite;
  final Widget? header;

  @override
  State<StudyMapBody> createState() => _StudyMapBodyState();
}

class _StudyMapBodyState extends State<StudyMapBody> {
  /// null = every subject.
  String? _subject;

  /// null = every group. Only used when the syllabus has Groups or Papers.
  String? _group;

  void _tap(BuildContext context, TopicView topic) {
    if (!topic.hasLesson) {
      HmToast.of(context).show('Lesson coming soon.');
      return;
    }
    widget.onOpenTopic?.call(topic);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final allSubjects = widget.map.subjects;
    final groups = groupSubjects(allSubjects);
    final group = groups.where((g) => g.label == _group).firstOrNull;
    // Subjects of the chosen group only; a flat syllabus keeps every subject.
    final subjects = group?.subjects ?? allSubjects;
    final shown = [
      for (final s in subjects)
        if (_subject == null || s.code == _subject) ...s.topics,
    ];
    final title = Semantics(
      header: true,
      child: Text(
        'Study Map',
        style: text.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
      ),
    );
    if (widget.lite) {
      return ListView(
        key: const Key('study-map'),
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          title,
          const SizedBox(height: HmSpace.lg),
          ?widget.header,
          if (groups.isEmpty)
            for (final subject in subjects)
              _LiteSubject(subject: subject, onTap: (t) => _tap(context, t))
          else
            for (final g in groups) ...[
              HmSectionTitle('${g.label}: ${g.lit} of ${g.total} lamps lit'),
              for (final subject in g.subjects)
                _LiteSubject(subject: subject, onTap: (t) => _tap(context, t)),
            ],
        ],
      );
    }
    Widget chip(String label, String? id) {
      final on = _subject == id;
      return Padding(
        padding: const EdgeInsets.only(right: HmSpace.sm),
        child: Semantics(
          button: true,
          selected: on,
          label: id == null ? 'All subjects' : label,
          excludeSemantics: true,
          child: InkWell(
            key: Key('map-filter-${id ?? 'all'}'),
            borderRadius: BorderRadius.circular(HmRadius.pill),
            onTap: () => setState(() => _subject = id),
            child: AnimatedContainer(
              duration: HmMotion.fast,
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
              decoration: BoxDecoration(
                color: on ? p.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(HmRadius.pill),
                border: Border.all(
                  color: on ? p.primary : p.outline,
                  width: HmBauhaus.stroke,
                ),
              ),
              child: Text(
                label,
                style: text.titleMedium?.copyWith(
                  color: on ? p.onPrimary : p.textMuted,
                  fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          key: const Key('study-map'),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.xl,
            HmSpace.lg,
            HmSpace.xl,
            120,
          ),
          children: [
            title,
            const SizedBox(height: HmSpace.md),
            if (groups.isNotEmpty) ...[
              GroupProgressStrip(
                groups: groups,
                selected: _group,
                onSelect: (g) => setState(() {
                  _group = g;
                  _subject = null;
                }),
              ),
              const SizedBox(height: HmSpace.md),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  chip('All', null),
                  for (final s in subjects) chip(s.name, s.code),
                ],
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            ?widget.header,
            if (shown.isNotEmpty) LevelStrip(topics: shown),
            if (shown.isEmpty)
              const HmEmptyView(title: 'No topics here yet.')
            else
              LampPath(
                topics: shown,
                onTap: widget.onOpenTopic == null
                    ? null
                    : (t) => _tap(context, t),
              ),
          ],
        ),
        if (shown.isNotEmpty)
          Positioned(
            left: HmSpace.xl,
            right: HmSpace.xl,
            bottom: HmSpace.md,
            child: LampSummary(topics: shown),
          ),
      ],
    );
  }
}

class _LiteSubject extends StatelessWidget {
  const _LiteSubject({required this.subject, required this.onTap});

  final SubjectView subject;
  final ValueChanged<TopicView> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            subject.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final topic in subject.topics)
          ListTile(
            key: Key('lite-topic-${topic.id}'),
            minTileHeight: 48,
            leading: ExcludeSemantics(
              child: CustomPaint(
                size: const Size.square(24),
                painter: LampPainter(
                  state: topic.lamp,
                  faint: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ),
            ),
            title: Text(topic.name),
            subtitle: Text(
              topic.hasLesson ? lampWords(topic.lamp) : 'Lesson coming soon',
            ),
            onTap: () => onTap(topic),
          ),
      ],
    );
  }
}

/// The Study Map tab: loads the main exam, then its map.
class StudyMapTab extends ConsumerWidget {
  const StudyMapTab({
    super.key,
    required this.onOpenTopic,
    this.actions,
    this.onStartCheck,
  });

  final ValueChanged<TopicView> onOpenTopic;

  /// When set, tapping a lamp with a check to offer opens the lamp sheet (recall, Gold, relight; BOLT-0017).
  final void Function(TopicView topic, CheckKind kind)? onStartCheck;

  /// Study entry points above the map (BOLT-0017): relight, practice, mistakes, PYQ Vault.
  final StudyActions? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final main = ref.watch(mainExamCodeProvider);
    return main.when(
      loading: () => const HmSkeletonList(label: 'Loading your Study Map'),
      error: (e, _) => HmErrorView(
        message: messageOf(e),
        onRetry: () => ref.invalidate(mainExamCodeProvider),
      ),
      data: (code) {
        if (code == null) {
          return const ChooseExamPrompt(
            message: 'Pick your main exam to see your Study Map.',
          );
        }
        final map = ref.watch(studyMapProvider(code));
        if (onStartCheck != null) {
          ref.watch(nextChecksProvider(code));
          ref.watch(learningPathProvider(code));
        }
        return map.when(
          loading: () => const HmSkeletonList(label: 'Loading your Study Map'),
          error: (e, _) => HmErrorView(
            message: messageOf(e),
            onRetry: () => ref.invalidate(studyMapProvider(code)),
          ),
          data: (m) => m.subjects.every((s) => s.topics.isEmpty)
              ? HmEmptyView(
                  art: null,
                  kind: HmIllustrationKind.book,
                  title: 'Your syllabus map is being prepared',
                  message:
                      'Our team is mapping this exam from its official '
                      'syllabus. Meanwhile, you can practise exam questions '
                      'that are already checked.',
                  actionLabel: actions == null ? null : 'Practise questions',
                  onAction: actions == null
                      ? null
                      : () => actions!.onPractice(code),
                )
              : _MapSkin(
                  colours: ref.watch(myMapSkinColoursProvider),
                  child: StudyMapBody(
                    map: m,
                    lite: ref.watch(liteModeProvider),
                    onOpenTopic: onStartCheck == null
                        ? onOpenTopic
                        : (t) => _openTopic(context, ref, code, t),
                    header: actions == null && onStartCheck == null
                        ? null
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (actions != null)
                                StudyActionsRow(
                                  actions: actions!,
                                  examCode: code,
                                ),
                              if (onStartCheck != null)
                                _ContinueCard(
                                  map: m,
                                  path: ref
                                      .watch(learningPathProvider(code))
                                      .value,
                                  onTap: (t) =>
                                      _openTopic(context, ref, code, t),
                                ),
                            ],
                          ),
                  ),
                ),
        );
      },
    );
  }
}

/// The equipped map skin: a soft wash of its colours behind the lamps. Low alpha, so lamps and text keep contrast.
class _MapSkin extends StatelessWidget {
  const _MapSkin({required this.colours, required this.child});

  final List<Color>? colours;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = colours;
    if (c == null) return child;
    final wash = [for (final x in c.take(3)) x.withValues(alpha: 0.10)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: wash.length == 1
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: wash,
              ),
        color: wash.length == 1 ? wash.first : null,
      ),
      child: child,
    );
  }
}

extension on StudyMapTab {
  void _openTopic(
    BuildContext context,
    WidgetRef ref,
    String code,
    TopicView t,
  ) {
    final lock = ref.read(learningPathProvider(code)).value?.blockedBy[t.id];
    if (lock != null) {
      final blocker = _topicById(
        ref.read(studyMapProvider(code)).value,
        lock.id,
      );
      showHmSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => _LockedSheet(
          topic: t,
          blockerName: lock.name,
          onGoToBlocker: blocker == null
              ? null
              : () {
                  Navigator.of(c).pop();
                  _openTopic(context, ref, code, blocker);
                },
        ),
      );
      return;
    }
    final next =
        ref.read(nextChecksProvider(code)).value?[t.id] ?? NextCheck.none;
    final actions = topicActions(
      next: next,
      lamp: t.lamp,
      hasLesson: t.hasLesson,
    );
    if (actions.every((a) => a.kind == null)) {
      onOpenTopic(t);
      return;
    }
    showHmSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => LampSheet(
        topic: t,
        actions: actions,
        onAction: (a) {
          Navigator.of(c).pop();
          final kind = a.kind;
          kind == null ? onOpenTopic(t) : onStartCheck!(t, kind);
        },
      ),
    );
  }
}

TopicView? _topicById(StudyMapView? map, String id) {
  for (final s in map?.subjects ?? const <SubjectView>[]) {
    for (final t in s.topics) {
      if (t.id == id) return t;
    }
  }
  return null;
}

/// Why a topic is closed: the topic before it must be lit first (server rule, linear path).
class _LockedSheet extends StatelessWidget {
  const _LockedSheet({
    required this.topic,
    required this.blockerName,
    required this.onGoToBlocker,
  });

  final TopicView topic;
  final String blockerName;
  final VoidCallback? onGoToBlocker;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        key: const Key('lamp-locked-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(topic.name, style: text.titleLarge),
            ),
            const SizedBox(height: 8),
            Text(
              'Light "$blockerName" first. This topic opens right after it, so each lesson builds on the last.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (onGoToBlocker != null)
              HmPrimaryButton(
                key: const Key('lamp-go-blocker'),
                label: 'Go to $blockerName',
                onPressed: onGoToBlocker,
              ),
          ],
        ),
      ),
    );
  }
}

/// "Continue where you left off": the one next topic on the linear path.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.map,
    required this.path,
    required this.onTap,
  });

  final StudyMapView map;
  final LearningPathView? path;
  final ValueChanged<TopicView> onTap;

  @override
  Widget build(BuildContext context) {
    final id = path?.continueTopicId;
    final topic = id == null ? null : _topicById(map, id);
    if (topic == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.lg),
      child: HmCard(
        key: const Key('study-continue'),
        onTap: () => onTap(topic),
        semanticLabel: 'Continue where you left off: ${topic.name}',
        child: ExcludeSemantics(
          child: Row(
            children: [
              const Icon(Icons.play_circle_rounded),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue where you left off',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(topic.name),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The lamp sheet (§5.1): the lamp's state in words and its checks, the server's next check first.
/// Gold is timed by the server, so it is disabled offline with the reason shown.
class LampSheet extends ConsumerWidget {
  const LampSheet({
    super.key,
    required this.topic,
    required this.actions,
    required this.onAction,
  });

  final TopicView topic;
  final List<TopicAction> actions;
  final ValueChanged<TopicAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(networkStateProvider).value?.online ?? true;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('lamp-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(topic.name, style: text.titleLarge),
            ),
            Text(lampWords(topic.lamp), style: text.bodyMedium),
            const SizedBox(height: 16),
            for (final (i, a) in actions.indexed) ...[
              if (i == 0)
                HmPrimaryButton(
                  key: Key('lamp-action-${a.kind?.name ?? 'lesson'}'),
                  label: a.label,
                  onPressed: a.needsConnection && !online
                      ? null
                      : () => onAction(a),
                )
              else
                HmSecondaryButton(
                  key: Key('lamp-action-${a.kind?.name ?? 'lesson'}'),
                  label: a.label,
                  onPressed: a.needsConnection && !online
                      ? null
                      : () => onAction(a),
                ),
              if (a.needsConnection && !online)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(StudyCopy.goldNeedsConnection),
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Callbacks for the study entry points; the app's router decides where they go.
typedef StudyActions = ({
  VoidCallback onRelight,
  ValueChanged<String> onPractice,
  VoidCallback onMistakes,
  ValueChanged<String> onPyqVault,
  VoidCallback? onSyllabus,
});

/// Relight first: the one clear next action (§10.1), then practice, mistakes and the PYQ Vault.
class StudyActionsRow extends StatelessWidget {
  const StudyActionsRow({
    super.key,
    required this.actions,
    required this.examCode,
  });

  final StudyActions actions;
  final String examCode;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    Widget action(
      Key key,
      String label,
      IconData icon,
      Color tint,
      VoidCallback onTap,
    ) => Expanded(
      child: HmCard(
        key: key,
        color: tint,
        onTap: onTap,
        semanticLabel: label,
        padding: const EdgeInsets.symmetric(
          vertical: HmSpace.md,
          horizontal: HmSpace.xs,
        ),
        child: ExcludeSemantics(
          child: Column(
            children: [
              Icon(icon, color: p.text, size: 26),
              const SizedBox(height: HmSpace.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          action(
            const Key('study-relight'),
            'Relight',
            Icons.local_fire_department_rounded,
            context.tint(HmTint.coral),
            actions.onRelight,
          ),
          const SizedBox(width: HmSpace.sm),
          action(
            const Key('study-practice'),
            'Practise',
            Icons.edit_rounded,
            context.tint(HmTint.amber),
            () => actions.onPractice(examCode),
          ),
          const SizedBox(width: HmSpace.sm),
          action(
            const Key('study-mistakes'),
            'Mistakes',
            Icons.replay_rounded,
            context.tint(HmTint.mint),
            actions.onMistakes,
          ),
          const SizedBox(width: HmSpace.sm),
          action(
            const Key('study-pyq'),
            'PYQ',
            Icons.inventory_2_rounded,
            context.tint(HmTint.sky),
            () => actions.onPyqVault(examCode),
          ),
          if (actions.onSyllabus != null) ...[
            const SizedBox(width: HmSpace.sm),
            action(
              const Key('study-syllabus'),
              'Syllabus',
              Icons.list_alt_rounded,
              context.tint(HmTint.cream),
              actions.onSyllabus!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Where the learner is on the path from Basics to Exam practice, and which level comes next.
class LevelStrip extends StatelessWidget {
  const LevelStrip({super.key, required this.topics});
  final List<TopicView> topics;

  @override
  Widget build(BuildContext context) {
    final levels = levelProgress(topics);
    if (levels.length < 2) return const SizedBox.shrink();
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final now = levels.indexWhere((l) => !l.done);
    final next = now >= 0 && now + 1 < levels.length ? levels[now + 1] : null;
    return Padding(
      key: const Key('level-strip'),
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: HmSpace.xs,
            runSpacing: HmSpace.xs,
            children: [
              for (var i = 0; i < levels.length; i++)
                Chip(
                  label: Text(
                    '${topicLevels[levels[i].level]}  ${levels[i].lit}/${levels[i].total}',
                  ),
                  backgroundColor: levels[i].done
                      ? p.primary.withValues(alpha: 0.18)
                      : null,
                  side: i == now
                      ? BorderSide(color: p.primary, width: 2)
                      : null,
                ),
            ],
          ),
          if (next != null)
            Padding(
              padding: const EdgeInsets.only(top: HmSpace.xs),
              child: Text(
                'Up next after ${topicLevels[levels[now].level]}: ${topicLevels[next.level]}',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}
