import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

/// Desk roles an Admin can give, with what each one opens.
const staffRoles = <(String, String, String)>[
  ('ADMIN', 'Admin', 'Everything, including staff and roles.'),
  ('OPS', 'Ops', 'Exam data changes, alerts, the stall and sticker codes.'),
  ('SUPPORT_AGENT', 'Support agent', 'Help tickets and sticker codes.'),
  ('MODERATOR', 'Moderator', 'Reports, squad chat and the feed.'),
  ('REVIEWER', 'Reviewer', 'Checks questions and lessons before they go live.'),
  ('CREATOR', 'Content editor', 'Writes questions and lessons in Studio.'),
  (
    'INSTITUTION_ADMIN',
    'Institution admin',
    'Their institution\'s students and seats.',
  ),
];

String staffRoleLabel(String role) => staffRoles
    .firstWhere((r) => r.$1 == role, orElse: () => (role, role, ''))
    .$2;

final staffListProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final r = await ref.watch(hmApiProvider).listStaff();
      return [
        for (final m in (r['members'] as List? ?? const []))
          if (m is Map<String, dynamic>) m,
      ];
    });

/// Admin Desk: Staff and roles (BOLT-0123). Add someone by email with a role, or take a role away. The person signs
/// in at Desk with that email and sets up an authenticator app the first time. Every change is audited.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  String _message(Object e) => e is HmApiException
      ? e.message
      : 'Something went wrong. Please try again.';

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final added = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _AddStaffDialog(),
    );
    if (added == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final changed = await ref
          .read(hmApiProvider)
          .grantStaffRole(added.$1, added.$2);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            changed
                ? '${added.$1} is now ${staffRoleLabel(added.$2)}.'
                : '${added.$1} already had that role.',
          ),
        ),
      );
      ref.invalidate(staffListProvider);
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  /// Switch a staff member off or on. The server refuses yourself and the last Admin.
  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
  ) async {
    final off = member['disabled'] == true;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .setStaffEnabled(
            '${member['userId']}',
            off,
            reason: off ? null : 'Switched off in Desk',
          );
      ref.invalidate(staffListProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            off ? 'Switched on.' : 'Switched off. Their sessions have ended.',
          ),
        ),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  /// For a lost or new phone: the person sets up a new authenticator the next time they sign in.
  Future<void> _resetAuthenticator(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
  ) async {
    final email = '${member['email'] ?? 'this person'}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset authenticator?'),
        content: Text(
          '$email will be signed out of Desk. Next time they sign in with their email code, '
          'they scan a new QR code with their authenticator app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('staff-reset-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .resetStaffAuthenticator('${member['userId']}');
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '$email will set up a new authenticator at next sign-in.',
          ),
        ),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
    String role,
  ) async {
    final email = '${member['email'] ?? 'this person'}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Remove ${staffRoleLabel(role)}?'),
        content: Text(
          '$email will lose ${staffRoleLabel(role)} access at once.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('staff-remove-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .revokeStaffRole('${member['userId']}', role);
      messenger.showSnackBar(
        SnackBar(content: Text('Removed ${staffRoleLabel(role)} from $email.')),
      );
      ref.invalidate(staffListProvider);
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffListProvider);
    final list = staff.value ?? const <Map<String, dynamic>>[];
    int holding(String role) => list
        .where(
          (m) => (m['roles'] as List? ?? const []).any(
            (r) => r is Map && r['role'] == role,
          ),
        )
        .length;
    return DeskPage(
      title: 'Staff and roles',
      subtitle:
          'Add a person by email and pick a role. They sign in at Desk with that email and set up an '
          'authenticator app the first time. Every change is recorded in the audit log.',
      pic: HmPic.meyWink,
      onRefresh: () async => ref.invalidate(staffListProvider),
      actions: [
        DeskButton(
          key: const Key('staff-add'),
          label: 'Add staff',
          icon: Icons.person_add_alt_1_rounded,
          onPressed: () => _add(context, ref),
        ),
      ],
      stats: [
        DeskStat(
          label: 'Staff',
          value: staff.whenOrNull(data: (m) => '${m.length}') ?? '–',
          icon: Icons.group_outlined,
        ),
        DeskStat(
          label: 'Admins',
          value: staff.hasValue ? '${holding('ADMIN')}' : '–',
          icon: Icons.admin_panel_settings_outlined,
        ),
        DeskStat(
          label: 'Ops',
          value: staff.hasValue ? '${holding('OPS')}' : '–',
          icon: Icons.event_note_outlined,
        ),
      ],
      children: [
        DeskCard(
          title: 'Team',
          child: staff.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _message(e),
              onAction: () => ref.invalidate(staffListProvider),
            ),
            data: (members) => members.isEmpty
                ? const DeskState(message: 'No staff yet.')
                : Column(
                    children: [
                      for (final m in members)
                        Container(
                          key: Key('staff-${m['userId']}'),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: DeskColors.border),
                            ),
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 220,
                                  maxWidth: 360,
                                ),
                                child: Text(
                                  '${m['email'] ?? 'No email'}',
                                  style: const TextStyle(
                                    color: DeskColors.text,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final r
                                      in (m['roles'] as List? ?? const []))
                                    if (r is Map)
                                      InputChip(
                                        key: Key(
                                          'staff-${m['userId']}-${r['role']}',
                                        ),
                                        label: Text(
                                          staffRoleLabel('${r['role']}'),
                                        ),
                                        onDeleted: () => _remove(
                                          context,
                                          ref,
                                          m,
                                          '${r['role']}',
                                        ),
                                        deleteButtonTooltipMessage:
                                            'Remove this role',
                                      ),
                                ],
                              ),
                              if (m['disabled'] == true)
                                const Chip(label: Text('Switched off')),
                              TextButton.icon(
                                key: Key('staff-${m['userId']}-toggle'),
                                icon: Icon(
                                  m['disabled'] == true
                                      ? Icons.toggle_off_outlined
                                      : Icons.toggle_on_outlined,
                                ),
                                label: Text(
                                  m['disabled'] == true
                                      ? 'Switch on'
                                      : 'Switch off',
                                ),
                                onPressed: () => _toggle(context, ref, m),
                              ),
                              TextButton.icon(
                                key: Key('staff-${m['userId']}-reset-2fa'),
                                icon: const Icon(Icons.phonelink_lock_outlined),
                                label: const Text('Reset authenticator'),
                                onPressed: () =>
                                    _resetAuthenticator(context, ref, m),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _AddStaffDialog extends StatefulWidget {
  const _AddStaffDialog();

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final _email = TextEditingController();
  String _role = 'OPS';
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    Navigator.pop(context, (email, _role));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Add staff'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('staff-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: _error,
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              Text('Role', style: text.titleSmall),
              RadioGroup<String>(
                groupValue: _role,
                onChanged: (v) => setState(() => _role = v ?? _role),
                child: Column(
                  children: [
                    for (final (id, label, what) in staffRoles)
                      RadioListTile<String>(
                        key: Key('staff-role-$id'),
                        value: id,
                        contentPadding: EdgeInsets.zero,
                        title: Text(label),
                        subtitle: Text(what),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('staff-add-confirm'),
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
