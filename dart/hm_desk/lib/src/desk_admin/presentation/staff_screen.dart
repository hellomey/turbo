import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

/// Desk roles an Admin can give, with what each one opens.
const staffRoles = <(String, String, String)>[
  ('ADMIN', 'Admin', 'Everything, including staff and roles.'),
  ('OPS', 'Ops', 'Exam data changes, alerts, the stall and sticker codes.'),
  ('SUPPORT_AGENT', 'Support agent', 'Help tickets and sticker codes.'),
  ('MODERATOR', 'Moderator', 'Reports and squad chat.'),
  ('REVIEWER', 'Reviewer', 'Checks questions and lessons before they go live.'),
  ('CREATOR', 'Creator', 'Writes questions and lessons in Studio.'),
  ('PUBLISHER', 'Publisher partner', 'Their own catalogue and orders.'),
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
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Staff and roles')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('staff-add'),
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add staff'),
      ),
      body: staff.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(staffListProvider),
            child: Text('${_message(e)} Try again'),
          ),
        ),
        data: (members) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(staffListProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Text(
                'Add a person by email and pick a role. They sign in at Desk with that email and set up an '
                'authenticator app the first time. Every change is recorded in the audit log.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (members.isEmpty)
                const Text('No staff yet.')
              else
                for (final m in members)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HmCard(
                      key: Key('staff-${m['userId']}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m['email'] ?? 'No email'}',
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final r in (m['roles'] as List? ?? const []))
                                if (r is Map)
                                  InputChip(
                                    key: Key(
                                      'staff-${m['userId']}-${r['role']}',
                                    ),
                                    label: Text(staffRoleLabel('${r['role']}')),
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
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              key: Key('staff-${m['userId']}-reset-2fa'),
                              icon: const Icon(Icons.phonelink_lock_outlined),
                              label: const Text('Reset authenticator'),
                              onPressed: () =>
                                  _resetAuthenticator(context, ref, m),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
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
