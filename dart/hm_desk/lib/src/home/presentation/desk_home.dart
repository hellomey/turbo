import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../desk_admin/presentation/email_usage_screen.dart';
import '../../desk_admin/presentation/roles_screen.dart';
import '../../desk_admin/presentation/staff_screen.dart';
import '../../desk_ops/presentation/challenges_screen.dart';
import '../../desk_ops/presentation/exam_changes_screen.dart';
import '../../desk_ops/presentation/focus_apps_screen.dart';
import '../../desk_ops/presentation/ops_screens.dart';
import '../../desk_finance/presentation/finance_screen.dart';
import '../../desk_growth/presentation/growth_screen.dart';
import '../../desk_institution/presentation/institutions_screen.dart';
import '../../desk_ops/presentation/paper_coverage_screen.dart';
import '../../desk_ops/presentation/content_coverage_screen.dart';
import '../../desk_ops/presentation/mocks_screen.dart';
import '../../desk_ops/presentation/paper_sources_screen.dart';
import '../../desk_ops/presentation/automation_log_screen.dart';
import '../../desk_ops/presentation/papers_desk_screen.dart';
import '../../desk_ops/presentation/sparks_skins_screen.dart';
import '../../desk_review/presentation/paper_questions_screen.dart';
import '../../desk_ops/presentation/tracks_screen.dart';
import '../../desk_review/presentation/review_screens.dart';
import '../../desk_review/presentation/question_bank_screen.dart';
import '../../desk_moderation/presentation/feed_screen.dart';
import '../../desk_moderation/presentation/moderation_screens.dart';
import '../../desk_studio/presentation/studio_screens.dart';
import '../../desk_support/presentation/support_screens.dart';
import '../../desk_users/presentation/users_screens.dart';
import '../../desk_ops/presentation/expo_bank_screen.dart';
import '../../desk_ops/presentation/stall_screen.dart';
import '../../desk_ops/presentation/sticker_codes_screen.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';
import 'desk_dashboard.dart';
import 'desk_global.dart';
import 'desk_notifications.dart';
import 'desk_ui.dart';

/// Plain-English role names (§16).
const deskRoleLabels = {
  'CREATOR': 'Content editor',
  'REVIEWER': 'Reviewer',
  'INSTITUTION_ADMIN': 'Institution admin',
  'SUPPORT_AGENT': 'Support agent',
  'MODERATOR': 'Moderator',
  'OPS': 'Ops',
  'FINANCE': 'Finance',
  'ADMIN': 'Admin',
};

/// A Desk section in the sidebar. [roles] empty means every Desk role. The server checks the role again on every call.
enum DeskSection {
  home('Overview', 'Home', Icons.home_outlined, {}),
  notifications(
    'Overview',
    'Notifications',
    Icons.notifications_none_rounded,
    {},
  ),
  stall('Stall', 'Stall', Icons.storefront_outlined, {
    'OPS',
    'ADMIN',
    'SUPPORT_AGENT',
  }),
  stickers('Stall', 'Sticker codes', Icons.verified_outlined, stickerCodeRoles),
  challenges('Stall', 'Challenges', Icons.emoji_events_outlined, {
    'OPS',
    'ADMIN',
    'PUBLISHER',
  }),
  expoBank('Stall', 'Challenge questions', Icons.quiz_outlined, {
    'OPS',
    'ADMIN',
    'PUBLISHER',
  }),
  support('People', 'Support', Icons.support_agent_rounded, {
    'SUPPORT_AGENT',
    'ADMIN',
  }),
  users('People', 'Users', Icons.people_alt_outlined, {
    'SUPPORT_AGENT',
    'OPS',
    'ADMIN',
  }),
  moderation('People', 'Moderation', Icons.shield_outlined, {
    'MODERATOR',
    'ADMIN',
  }),
  feed('People', 'Feed', Icons.dynamic_feed_outlined, {'MODERATOR', 'ADMIN'}),
  review('Content', 'Review', Icons.fact_check_outlined, {'REVIEWER', 'ADMIN'}),
  questionBank('Content', 'Questions', Icons.table_rows_outlined, {
    'CREATOR',
    'REVIEWER',
    'OPS',
    'ADMIN',
  }),
  corrections(
    'Content',
    'Correction log',
    Icons.report_gmailerrorred_outlined,
    {'REVIEWER', 'ADMIN'},
  ),
  paperQuestions('Content', 'Paper questions', Icons.quiz_outlined, {
    'REVIEWER',
    'OPS',
    'ADMIN',
  }),
  studio('Content', 'Studio', Icons.edit_note_rounded, {'CREATOR', 'ADMIN'}),
  opsHome('Operations', 'Ops', Icons.dashboard_customize_outlined, {
    'OPS',
    'ADMIN',
  }),
  examChanges('Operations', 'Exam changes', Icons.event_note_outlined, {
    'OPS',
    'ADMIN',
  }),
  examAlerts('Operations', 'Exam Alerts', Icons.campaign_outlined, {
    'OPS',
    'ADMIN',
  }),
  growth('Operations', 'Growth', Icons.insights_outlined, {'OPS', 'ADMIN'}),
  tracks('Operations', 'Tracks', Icons.layers_outlined, {'OPS', 'ADMIN'}),
  papers('Operations', 'Question papers', Icons.description_outlined, {
    'OPS',
    'ADMIN',
  }),
  paperCoverage('Operations', 'Paper coverage', Icons.stacked_bar_chart, {
    'OPS',
    'ADMIN',
  }),
  contentCoverage('Operations', 'Content coverage', Icons.analytics_outlined, {
    'OPS',
    'ADMIN',
  }),
  mocks('Operations', 'Mock tests', Icons.fact_check_outlined, {
    'OPS',
    'ADMIN',
  }),
  paperSources('Operations', 'Paper sources', Icons.travel_explore_outlined, {
    'OPS',
    'ADMIN',
  }),
  automationLog('Operations', 'Automation log', Icons.smart_toy_outlined, {
    'OPS',
    'ADMIN',
  }),
  focusApps('Operations', 'Distracting apps', Icons.app_blocking_outlined, {
    'OPS',
    'ADMIN',
  }),
  flags('Operations', 'Flags and switches', Icons.toggle_on_outlined, {
    'OPS',
    'ADMIN',
  }),
  finance('Money', 'Finance', Icons.payments_outlined, {'FINANCE', 'ADMIN'}),
  sparksSkins('Money', 'Sparks and skins', Icons.palette_outlined, {
    'OPS',
    'FINANCE',
    'SUPPORT_AGENT',
    'ADMIN',
  }),
  institutions('Money', 'Institutions', Icons.school_outlined, {
    'ADMIN',
    'INSTITUTION_ADMIN',
  }),
  staff('Admin', 'Staff and roles', Icons.group_outlined, {'ADMIN'}),
  roleDefs('Admin', 'Role definitions', Icons.rule_folder_outlined, {'ADMIN'}),
  emailUsage('Admin', 'Email and OTP usage', Icons.forward_to_inbox_outlined, {
    'ADMIN',
  }),
  audit('Admin', 'Audit log', Icons.receipt_long_outlined, {'ADMIN'});

  const DeskSection(this.group, this.label, this.icon, this.roles);
  final String group;
  final String label;
  final IconData icon;
  final Set<String> roles;

  bool openTo(List<String> held) => roles.isEmpty
      ? held.any(deskRoleLabels.containsKey)
      : held.any(roles.contains);

  Widget build(List<String> held) => switch (this) {
    DeskSection.home => const DeskDashboard(),
    DeskSection.notifications => const DeskNotificationsScreen(),
    DeskSection.questionBank => const QuestionBankScreen(),
    DeskSection.stall => const StallScreen(),
    DeskSection.stickers => const StickerCodesScreen(),
    DeskSection.challenges => const ChallengesScreen(),
    DeskSection.expoBank => const ExpoBankScreen(),
    DeskSection.support => const SupportScreen(),
    DeskSection.users => const UsersScreen(),
    DeskSection.moderation => const ModerationScreen(),
    DeskSection.feed => const DeskFeedScreen(),
    DeskSection.review => const _ReviewHost(),
    DeskSection.corrections => const CorrectionLogScreen(),
    DeskSection.paperQuestions => const PaperQuestionsScreen(),
    DeskSection.studio => const StudioScreen(),
    DeskSection.opsHome => const _OpsHost(),
    DeskSection.examChanges => const ExamChangesScreen(),
    DeskSection.examAlerts => const ExamAlertsScreen(),
    DeskSection.growth => const GrowthScreen(),
    DeskSection.tracks => const TracksScreen(),
    DeskSection.papers => const PapersDeskScreen(),
    DeskSection.paperCoverage => const PaperCoverageScreen(),
    DeskSection.contentCoverage => ContentCoverageScreen(
      isAdmin: held.contains('ADMIN'),
    ),
    DeskSection.mocks => const MocksDeskScreen(),
    DeskSection.paperSources => const PaperSourcesScreen(),
    DeskSection.automationLog => const AutomationLogScreen(),
    DeskSection.focusApps => const FocusAppsDeskScreen(),
    DeskSection.flags => FlagsScreen(isAdmin: held.contains('ADMIN')),
    DeskSection.finance => FinanceScreen(isAdmin: held.contains('ADMIN')),
    DeskSection.sparksSkins => SparksSkinsScreen(roles: held),
    DeskSection.institutions => InstitutionsScreen(
      isAdmin: held.contains('ADMIN'),
    ),
    DeskSection.staff => const StaffScreen(),
    DeskSection.roleDefs => const RolesScreen(),
    DeskSection.emailUsage => const EmailUsageScreen(),
    DeskSection.audit => const AuditLogScreen(),
  };
}

class DeskSectionNotifier extends Notifier<DeskSection> {
  @override
  DeskSection build() => DeskSection.home;
  void go(DeskSection s) => state = s;
}

/// The open Desk section. Pages switch sections through this, so the sidebar always matches.
final deskSectionProvider = NotifierProvider<DeskSectionNotifier, DeskSection>(
  DeskSectionNotifier.new,
);

/// Desk shell (design/ui/desk): sidebar, header and the open section. The sidebar becomes an icon rail on tablets
/// and a drawer on phones. Only sections the signed-in roles can open are listed.
class DeskHome extends ConsumerWidget {
  const DeskHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(deskSignInProvider).me;
    final held = me?.roles ?? const <String>[];
    final sections = [
      for (final s in DeskSection.values)
        if (s.openTo(held)) s,
    ];
    var current = ref.watch(deskSectionProvider);
    if (!sections.contains(current)) current = DeskSection.home;
    final width = MediaQuery.sizeOf(context).width;
    final mode = width >= DeskBreak.sidebar
        ? _NavMode.full
        : width >= DeskBreak.rail
        ? _NavMode.rail
        : _NavMode.drawer;
    final nav = _Sidebar(
      sections: sections,
      current: current,
      compact: mode == _NavMode.rail,
      email: me?.email ?? '',
      roles: [
        for (final r in held)
          if (deskRoleLabels[r] != null) deskRoleLabels[r]!,
      ],
      onSelect: (s) {
        ref.read(deskSectionProvider.notifier).go(s);
        if (mode == _NavMode.drawer) Navigator.of(context).maybePop();
      },
    );
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: DeskColors.bg,
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: DeskColors.amber,
          onPrimary: const Color(0xFF2B1A05),
          surface: DeskColors.surface,
        ),
      ),
      child: Scaffold(
        backgroundColor: DeskColors.bg,
        drawer: mode == _NavMode.drawer
            ? Drawer(backgroundColor: DeskColors.bg, width: 280, child: nav)
            : null,
        body: Row(
          children: [
            if (mode != _NavMode.drawer) nav,
            Expanded(
              child: Column(
                children: [
                  _Header(
                    section: current,
                    showMenu: mode == _NavMode.drawer,
                    sections: sections,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: KeyedSubtree(
                        key: ValueKey(current),
                        child: current.build(held),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _NavMode { full, rail, drawer }

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.sections,
    required this.current,
    required this.compact,
    required this.email,
    required this.roles,
    required this.onSelect,
  });

  final List<DeskSection> sections;
  final DeskSection current;
  final bool compact;
  final String email;
  final List<String> roles;
  final ValueChanged<DeskSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<DeskSection>>{};
    for (final s in sections) {
      (groups[s.group] ??= []).add(s);
    }
    return Container(
      width: compact ? 76 : 260,
      decoration: const BoxDecoration(
        color: DeskColors.bg,
        border: Border(right: BorderSide(color: DeskColors.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(compact ? 0 : 22, 22, 12, 18),
              child: Row(
                mainAxisAlignment: compact
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  const HmPicture(HmPic.logo, width: 34, height: 34),
                  if (!compact) ...[
                    const SizedBox(width: 10),
                    const Text(
                      'HeyMey',
                      style: TextStyle(
                        color: DeskColors.amber,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 22,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: DeskColors.border,
                    ),
                    const Text(
                      'Desk',
                      style: TextStyle(
                        color: DeskColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16),
                children: [
                  for (final g in groups.entries) ...[
                    if (!compact && g.key != 'Overview')
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 0, 6),
                        child: Text(
                          g.key,
                          style: const TextStyle(
                            color: DeskColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else if (compact)
                      const SizedBox(height: 8),
                    for (final s in g.value)
                      _NavItem(
                        section: s,
                        active: s == current,
                        compact: compact,
                        onTap: () => onSelect(s),
                      ),
                  ],
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(HmSpace.md),
              padding: const EdgeInsets.all(HmSpace.md),
              decoration: BoxDecoration(
                color: DeskColors.surface,
                borderRadius: BorderRadius.circular(HmRadius.md),
                border: Border.all(color: DeskColors.border),
              ),
              child: compact
                  ? Tooltip(
                      message: email,
                      child: _Initial(email: email),
                    )
                  : Row(
                      children: [
                        _Initial(email: email),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: DeskColors.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                roles.isEmpty
                                    ? 'Your role: none'
                                    : 'Your role: ${roles.join(', ')}',
                                key: const Key('desk-roles'),
                                style: const TextStyle(
                                  color: DeskColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.email});
  final String email;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 18,
    backgroundColor: DeskColors.amber,
    child: Text(
      email.isEmpty ? '?' : email[0].toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF2B1A05),
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.active,
    required this.compact,
    required this.onTap,
  });
  final DeskSection section;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? DeskColors.amber : DeskColors.text;
    final item = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 4),
      padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14, vertical: 11),
      decoration: BoxDecoration(
        color: active ? const Color(0x2EF5A524) : Colors.transparent,
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(
          color: active ? const Color(0xB3F5A524) : Colors.transparent,
        ),
        boxShadow: active
            ? const [BoxShadow(color: Color(0x33F5A524), blurRadius: 14)]
            : null,
      ),
      child: Row(
        mainAxisAlignment: compact
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(section.icon, size: 21, color: color),
          if (!compact) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                section.label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      selected: active,
      button: true,
      label: section.label,
      child: Tooltip(
        message: compact ? section.label : '',
        child: InkWell(
          key: Key('nav-${section.name}'),
          borderRadius: BorderRadius.circular(HmRadius.md),
          onTap: onTap,
          child: item,
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.section,
    required this.showMenu,
    required this.sections,
  });
  final DeskSection section;
  final bool showMenu;
  final List<DeskSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staging =
        ref.watch(apiConfigProvider).baseUrl.contains('staging') ||
        ref.watch(apiConfigProvider).baseUrl.contains('localhost');
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DeskColors.border)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (c) => IconButton(
                key: const Key('desk-menu'),
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded, color: DeskColors.text),
                onPressed: () => Scaffold.of(c).openDrawer(),
              ),
            ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (!showMenu)
                    TextSpan(
                      text: '${section.group}  /  ',
                      style: const TextStyle(color: DeskColors.muted),
                    ),
                  TextSpan(
                    text: section.label,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17),
            ),
          ),
          DeskSearchButton(sections: sections),
          const SizedBox(width: 8),
          const DeskBell(),
          const SizedBox(width: 8),
          DeskChip(
            staging ? 'Staging' : 'Production',
            color: staging ? DeskColors.info : DeskColors.danger,
            solid: true,
          ),
          const SizedBox(width: 12),
          TextButton.icon(
            key: const Key('desk-logout'),
            onPressed: ref.read(deskSignInProvider.notifier).logout,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: DeskColors.danger,
            ),
            label: Text(
              MediaQuery.sizeOf(context).width < 480 ? '' : 'Log out',
              style: const TextStyle(
                color: DeskColors.danger,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewHost extends ConsumerWidget {
  const _ReviewHost();
  @override
  Widget build(BuildContext context, WidgetRef ref) => ReviewScreen(
    onOpenCorrections: () =>
        ref.read(deskSectionProvider.notifier).go(DeskSection.corrections),
  );
}

class _OpsHost extends ConsumerWidget {
  const _OpsHost();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(DeskSection s) => ref.read(deskSectionProvider.notifier).go(s);
    return OpsHomeScreen(
      onExamChanges: () => go(DeskSection.examChanges),
      onAlerts: () => go(DeskSection.examAlerts),
      onFlags: () => go(DeskSection.flags),
    );
  }
}
