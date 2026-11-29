import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../application/onboarding_controller.dart';
import '../domain/profile_draft.dart';
import 'onboarding_page.dart';

/// Step 2, one question per screen (BOLT-0121): qualification, community, Tamil medium, then special
/// categories. Mey asks each question; answers are big one-tap cards. "Next" moves on, the last screen checks
/// the exams. The only text field is the optional degree subject (§17.1).
class AnswersStep extends ConsumerStatefulWidget {
  const AnswersStep({super.key});

  @override
  ConsumerState<AnswersStep> createState() => _AnswersStepState();
}

class _AnswersStepState extends ConsumerState<AnswersStep> {
  int _page = 0;
  static const _pages = 4;

  void _back() {
    if (_page == 0) {
      ref.read(onboardingControllerProvider.notifier).back();
    } else {
      setState(() => _page--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final d = state.draft;

    final (title, say, pose, body, ready) = switch (_page) {
      0 => (
        'Your studies',
        'Which is the highest you have finished?',
        HmPic.meyThink,
        <Widget>[
          _Options(
            children: [
              for (final q in QualificationChoice.values)
                _Option(
                  key: Key('qualification-${q.wire}'),
                  label: q.label,
                  selected: d.qualification == q,
                  onTap: () => c.setQualification(q),
                ),
            ],
          ),
          if (d.qualification?.asksDegreeSubject ?? false) ...[
            const SizedBox(height: HmSpace.md),
            TextFormField(
              key: const Key('degree-subject'),
              initialValue: d.degreeSubject,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: 'Degree subject (optional)',
                hintText: 'For example: Mathematics',
                filled: true,
                fillColor: context.hm.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(HmRadius.lg),
                ),
              ),
              onChanged: c.setDegreeSubject,
            ),
          ],
        ],
        d.qualification != null,
      ),
      1 => (
        'Your community',
        'Which community are you in? We use it only for age limits and reserved seats.',
        HmPic.meyWave,
        <Widget>[
          _Options(
            children: [
              for (final cm in CommunityChoice.values)
                _Option(
                  key: Key('community-${cm.wire}'),
                  label: cm.label,
                  hint: cm.meaning,
                  selected: d.community == cm,
                  onTap: () => c.setCommunity(cm),
                ),
            ],
          ),
        ],
        d.community != null,
      ),
      2 => (
        'Tamil medium',
        'Did you study in Tamil medium (PSTM)? It can give you priority in some posts.',
        HmPic.meyWink,
        <Widget>[
          _Options(
            children: [
              _Option(
                key: const Key('pstm-yes'),
                label: 'Yes',
                selected: d.pstm == true,
                onTap: () => c.setPstm(true),
              ),
              _Option(
                key: const Key('pstm-no'),
                label: 'No',
                selected: d.pstm == false,
                onTap: () => c.setPstm(false),
              ),
            ],
          ),
        ],
        d.pstm != null,
      ),
      _ => (
        'Almost there',
        'Tap any that apply. We use this only to check age relaxations. You can skip this.',
        HmPic.meyCheer,
        <Widget>[
          for (final s in SpecialCategoryChoice.values)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: _Option(
                key: Key('special-${s.wire}'),
                label: s.label,
                selected: d.specialCategories.contains(s),
                multi: true,
                onTap: () => c.toggleSpecialCategory(s),
              ),
            ),
        ],
        d.isComplete,
      ),
    };

    final last = _page == _pages - 1;
    return AnimatedSwitcher(
      duration: HmModes.reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
      child: OnboardingPage(
        key: ValueKey(_page),
        title: title,
        subtitle: say,
        pose: pose,
        children: [
          // Little dots: which of the four questions this is.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _pages; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i <= _page
                        ? context.hm.primary
                        : const Color(0xFFE6DED0),
                    borderRadius: BorderRadius.circular(HmRadius.pill),
                  ),
                ),
            ],
          ),
          const SizedBox(height: HmSpace.lg),
          ...body,
          StepError(state.error),
          const SizedBox(height: HmSpace.xl),
          if (last)
            HmPrimaryButton(
              key: const Key('answers-check'),
              label: 'Check my exams',
              busy: state.busy,
              onPressed: d.isComplete ? c.checkEligibility : null,
            )
          else
            HmPrimaryButton(
              key: const Key('answers-next'),
              label: 'Next',
              onPressed: ready ? () => setState(() => _page++) : null,
            ),
          const SizedBox(height: HmSpace.sm),
          HmSecondaryButton(label: 'Back', onPressed: _back),
        ],
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cols = box.maxWidth >= 420 ? 2 : 1;
      final w = (box.maxWidth - HmSpace.sm * (cols - 1)) / cols;
      return Wrap(
        spacing: HmSpace.sm,
        runSpacing: HmSpace.sm,
        children: [for (final c in children) SizedBox(width: w, child: c)],
      );
    },
  );
}

/// A big answer card: white, amber with a tick when chosen.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
    this.multi = false,
  });

  final String label;
  final String? hint;
  final bool selected;
  final bool multi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: hint == null ? label : '$label, $hint',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HmRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.lg,
            vertical: HmSpace.md,
          ),
          decoration: BoxDecoration(
            color: selected ? HmTint.amber : p.surface,
            borderRadius: BorderRadius.circular(HmRadius.lg),
            border: Border.all(
              color: selected ? p.primary : p.outline,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  selected
                      ? (multi
                            ? Icons.check_box_rounded
                            : Icons.check_circle_rounded)
                      : (multi
                            ? Icons.check_box_outline_blank_rounded
                            : Icons.radio_button_unchecked_rounded),
                  key: ValueKey(selected),
                  color: selected ? p.primary : p.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
