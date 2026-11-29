import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../desk_ops/presentation/exam_changes_screen.dart';
import '../../desk_ops/presentation/sticker_codes_screen.dart';
import '../../desk_ops/presentation/stall_screen.dart';
import '../../desk_admin/presentation/staff_screen.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';

/// Plain-English role names (§16).
const deskRoleLabels = {
  'CREATOR': 'Creator',
  'REVIEWER': 'Reviewer',
  'PUBLISHER': 'Publisher partner',
  'INSTITUTION_ADMIN': 'Institution admin',
  'SUPPORT_AGENT': 'Support agent',
  'MODERATOR': 'Moderator',
  'OPS': 'Ops',
  'ADMIN': 'Admin',
};

/// The eight Desk areas (§15). Built in Phase 4; the server decides access.
const deskAreas = [
  ('Support Desk', 'Reply to help tickets.', Icons.support_agent),
  ('Moderation Desk', 'Act on reports.', Icons.shield_outlined),
  ('Review Desk', 'Check questions and lessons.', Icons.fact_check_outlined),
  ('Ops Desk', 'Exam data, alerts and events.', Icons.event_note_outlined),
  ('Admin Desk', 'Staff and roles.', Icons.admin_panel_settings_outlined),
  ('Institution Desk', 'Students, seats and mocks.', Icons.school_outlined),
  ('Studio', 'Create and upload content.', Icons.edit_note_outlined),
  (
    'Partner Desk',
    'Catalogue, stock and orders.',
    Icons.local_shipping_outlined,
  ),
];

/// Stall sticker check (CLAUDE.md section 8). Shown first, and only to roles in [stickerCodeRoles].
/// Stall dashboard (BOLT-0122): counts, stickers given and the weekly board.
const stallArea = (
  'Stall',
  "Expo counts, stickers given and this week's leaderboard.",
  Icons.storefront_outlined,
);

const stickerCodesArea = (
  'Sticker codes',
  "Check a visitor's code and give one sticker.",
  Icons.verified_outlined,
);

class DeskHome extends ConsumerWidget {
  const DeskHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deskSignInProvider);
    final me = state.me;
    final text = Theme.of(context).textTheme;
    final held = me?.roles ?? const <String>[];
    // Areas that are built, and who may open them. The server checks the role again on every call.
    final open = <String, Widget Function()>{
      if (held.contains('ADMIN')) 'Admin Desk': () => const StaffScreen(),
      if (held.contains('OPS') || held.contains('ADMIN'))
        'Ops Desk': () => const ExamChangesScreen(),
      if (held.any(stickerCodeRoles.contains))
        stallArea.$1: () => const StallScreen(),
      if (held.any(stickerCodeRoles.contains))
        stickerCodesArea.$1: () => const StickerCodesScreen(),
    };
    final roles = [
      for (final r in me?.roles ?? const <String>[])
        if (deskRoleLabels.containsKey(r)) deskRoleLabels[r]!,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('HeyMey Desk'),
        actions: [
          TextButton(
            key: const Key('desk-logout'),
            onPressed: ref.read(deskSignInProvider.notifier).logout,
            child: const Text('Log out'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Signed in as ${me?.email ?? ''}', style: text.bodyLarge),
          const SizedBox(height: 4),
          Text(
            roles.isEmpty
                ? 'Your role: none'
                : 'Your role: ${roles.join(', ')}',
            key: const Key('desk-roles'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, c) {
              final columns = (c.maxWidth / 280).floor().clamp(1, 4);
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.8,
                children: [
                  for (final (title, body, icon) in [
                    if (open.containsKey(stallArea.$1)) stallArea,
                    if (open.containsKey(stickerCodesArea.$1)) stickerCodesArea,
                    ...deskAreas,
                  ])
                    HmCard(
                      semanticLabel: open.containsKey(title)
                          ? '$title. Open.'
                          : '$title. Coming in a later update.',
                      onTap: open.containsKey(title)
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => open[title]!(),
                              ),
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon),
                          const SizedBox(height: 8),
                          Text(title, style: text.titleMedium),
                          Text(body, style: text.bodySmall),
                          const Spacer(),
                          Text(
                            open.containsKey(title) ? 'Open' : 'Coming soon',
                            style: text.labelMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
