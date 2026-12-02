import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/next_action.dart';

/// Today's one big action (engagement step 1, "lazy thumb"): the next step with its reason and a full-width
/// button at the bottom of the card, where the thumb rests, plus a two-minute option for low-energy days.
/// One tap starts the activity itself, not a menu.
class NextActionHero extends StatelessWidget {
  const NextActionHero({
    super.key,
    required this.next,
    required this.onOpen,
    this.note,
  });

  /// A short line above the buttons, such as "Done. Well done." once today's plan step is finished.
  final String? note;

  final NextActions next;
  final ValueChanged<NextAction> onOpen;

  @override
  Widget build(BuildContext context) {
    final a = next.primary;
    final quick = next.quick;
    final m = a.minutesLabel;
    final resume = a.kind == NextActionKind.resume;
    return HmBentoHero(
      key: const Key('today-next'),
      eyebrow: resume ? 'Pick up where you stopped' : 'Your next step',
      title: resume ? 'Continue: ${a.title}' : a.title,
      message: a.reason,
      pic: switch (a.kind) {
        NextActionKind.relight => HmPic.lampLit,
        NextActionKind.setUpPlan => HmPic.meyThink,
        NextActionKind.map => HmPic.meyHoldLamp,
        _ => HmPic.meyReading,
      },
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (note != null) ...[
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: context.hm.success),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(child: Text(note!)),
                ],
              ),
            ),
            const SizedBox(height: HmSpace.md),
          ],
          HmPrimaryButton(
            key: const Key('today-next-start'),
            label: m == null ? a.verb : '${a.verb} · $m',
            semanticLabel: '${a.verb} ${a.title}${m == null ? '' : ', $m'}',
            icon: Icons.play_arrow_rounded,
            onPressed: () => onOpen(a),
          ),
          if (quick != null) ...[
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('today-next-quick'),
              label: '2-minute session',
              semanticLabel:
                  '2-minute session: ${quick.title}. ${quick.reason}',
              icon: Icons.bolt_rounded,
              onPressed: () => onOpen(quick),
            ),
          ],
        ],
      ),
    );
  }
}
