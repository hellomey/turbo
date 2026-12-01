import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

/// The tab shell (plan v2 §4): Today · Map · + · Alerts · Play. The + opens the create sheet (it is not a tab).
/// The Me tab is gone: my photo on Today opens the profile side sheet (this Scaffold's drawer).
/// Signed in, it starts the BOLT-0016 sync triggers and shows the outbox note (§39).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Bar items. Index 2 is the + button; branches are Today 0, Map 1, Alerts 2, Play 3.
  static const tabs = [
    HmNavItem(
      label: 'Today',
      icon: Icons.wb_sunny_outlined,
      selectedIcon: Icons.wb_sunny_rounded,
    ),
    HmNavItem(
      label: 'Map',
      icon: Icons.local_fire_department_outlined,
      selectedIcon: Icons.local_fire_department_rounded,
    ),
    HmNavItem(
      label: 'Create',
      icon: Icons.add_circle_rounded,
      selectedIcon: Icons.add_circle_rounded,
    ),
    HmNavItem(
      label: 'Alerts',
      icon: Icons.notifications_none_rounded,
      selectedIcon: Icons.notifications_rounded,
    ),
    HmNavItem(
      label: 'Play',
      icon: Icons.casino_outlined,
      selectedIcon: Icons.casino_rounded,
    ),
  ];

  static const _create = 2;

  static int navIndexOf(int branch) => branch < _create ? branch : branch + 1;
  static int branchOf(int nav) => nav < _create ? nav : nav - 1;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  HmApi? _api;
  bool _profileSheetOpen = false;

  @override
  void dispose() {
    _api?.profileRequired.removeListener(_onProfileRequired);
    super.dispose();
  }

  /// The server answered PROFILE_REQUIRED: this account has no saved date of birth, so ask for it once.
  Future<void> _onProfileRequired() async {
    if (!mounted || _profileSheetOpen) return;
    _profileSheetOpen = true;
    final api = ref.read(hmApiProvider);
    try {
      final saved = await showProfileRequiredSheet(
        context,
        now: ref.read(clockProvider)(),
        save: api.putProfile,
        onSignOut: () {
          Navigator.of(context).pop(false);
          ref.read(meProvider.notifier).logout();
        },
      );
      if (saved && mounted) ref.invalidate(meProvider);
    } finally {
      _profileSheetOpen = false;
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final api = ref.read(hmApiProvider);
      api.profileRequired.addListener(_onProfileRequired);
      _api = api;
      ref.read(syncStatusProvider.notifier).start();
      // Exam names everywhere come from the catalogue (plan v2 Phase 3).
      ref.read(tracksProvider.future).ignore();
      // A friend's invite code from onboarding is claimed once the learner is signed in with email (plan v2 Phase 4).
      unawaited(_claimInviteCode());
      // Push token (BOLT-0018): a no-op until Firebase is set up (U-notifications, D-…-33).
      unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
    });
  }

  Future<void> _claimInviteCode() async {
    try {
      final me = await ref.read(meProvider.future);
      await claimPendingInviteCode(
        pending: ref.read(pendingInviteCodeProvider),
        api: ref.read(hmApiProvider),
        isGuest: me.isGuest,
      );
    } on Object {
      // Kept on the phone; tried again next time the app opens.
    }
  }

  void _create(BuildContext context) => showCreateSheet(
    context,
    onWrite: (kind) => context.push('/compose?kind=$kind'),
    onFocus: () => context.push('/focus'),
    onMock: () => context.push('/exam-hall'),
    onGroup: () => context.push('/squad'),
    onRoom: () => context.push('/rooms'),
  );

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return Scaffold(
      drawer: ProfileSideSheet(
        links: SideSheetLinks(
          onProfile: () => context.push('/profile'),
          onStats: () => context.push('/stats'),
          onPlan: () => context.push('/plan'),
          onSubscription: () => context.push('/store'),
          onReceipts: () => context.push('/receipts'),
          onSaved: () => context.push('/saved'),
          onGroups: () => context.push('/squad'),
          onInvite: () => context.push('/invite'),
          onInstitute: () => context.push('/institute'),
          onTrophies: () => context.push('/leaderboard'),
          onRankings: () => context.push('/rankings'),
          onSettings: () => context.push('/settings'),
          onNotifications: () => context.push('/alert-settings'),
          onHelp: () => context.push('/help'),
          onLogout: () => ref.read(meProvider.notifier).logout(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SyncStatusBar(),
            Expanded(child: shell),
          ],
        ),
      ),
      bottomNavigationBar: HmBottomNav(
        items: AppShell.tabs,
        currentIndex: AppShell.navIndexOf(shell.currentIndex),
        onSelect: (i) {
          if (i == AppShell._create) {
            _create(context);
            return;
          }
          final b = AppShell.branchOf(i);
          shell.goBranch(b, initialLocation: b == shell.currentIndex);
        },
      ),
    );
  }
}

/// Shown when the server needs a newer app (X-Min-App-Version, §37).
class UpdateRequiredView extends StatelessWidget {
  const UpdateRequiredView({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: HmErrorView(message: 'Please update HeyMey to continue.'),
  );
}
