// Finance (plan v2 Phase 1): Razorpay payments, newest first, with totals. FINANCE or ADMIN.
// Refunds are issued from the Razorpay dashboard; the webhook then marks the payment refunded here.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'plans_card.dart';

class FinanceFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? s) => state = s;
}

final financeFilterProvider = NotifierProvider<FinanceFilter, String?>(
  FinanceFilter.new,
);

final deskPaymentsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref
      .watch(hmApiProvider)
      .deskPayments(status: ref.watch(financeFilterProvider)),
);

String _inr(num paise) {
  final r = (paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2);
  return '₹$r';
}

class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key, this.isAdmin = false});
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskPaymentsProvider);
    final filter = ref.watch(financeFilterProvider);
    final totals = Map<String, dynamic>.from(
      (data.value?['totals'] as Map?) ?? const {},
    );
    return DeskPage(
      title: 'Finance',
      subtitle:
          'Every Razorpay payment, with GST included in the amount. Refund '
          'from the Razorpay dashboard; it shows here as refunded.',
      pic: HmPic.coin,
      onRefresh: () async => ref.invalidate(deskPaymentsProvider),
      stats: [
        DeskStat(
          label: 'Paid, last 24 h',
          value: _inr((totals['todayPaise'] as num?) ?? 0),
          sub: '${totals['todayCount'] ?? 0} payments',
          icon: Icons.today_outlined,
        ),
        DeskStat(
          label: 'Paid, all time',
          value: _inr((totals['paidPaise'] as num?) ?? 0),
          sub: '${totals['paidCount'] ?? 0} payments',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
      children: [
        PlansCard(isAdmin: isAdmin),
        DeskCard(
          title: 'Payments',
          trailing: Wrap(
            spacing: 8,
            children: [
              for (final (value, label) in const [
                (null, 'All'),
                ('paid', 'Paid'),
                ('pending', 'Waiting'),
                ('failed', 'Not completed'),
                ('refunded', 'Refunded'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: filter == value,
                  onSelected: (_) =>
                      ref.read(financeFilterProvider.notifier).set(value),
                ),
            ],
          ),
          child: data.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: e is HmApiException
                  ? e.message
                  : 'Something went wrong. Please try again.',
              onAction: () => ref.invalidate(deskPaymentsProvider),
            ),
            data: (d) {
              final items = (d['items'] as List? ?? const [])
                  .map((e) => Map<String, dynamic>.from(e as Map))
                  .toList();
              if (items.isEmpty) {
                return const DeskState(
                  message: 'No payments here yet.',
                  pic: HmPic.meyThink,
                );
              }
              return Column(
                children: [
                  for (final p in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(switch (p['status']) {
                        'paid' => Icons.check_circle_outline,
                        'refunded' => Icons.undo_rounded,
                        'failed' => Icons.cancel_outlined,
                        _ => Icons.hourglass_empty_rounded,
                      }),
                      title: Text('${p['title']}'),
                      subtitle: SelectableText(
                        [
                          '${p['createdAt']}'
                              .replaceFirst('T', ' ')
                              .split('.')
                              .first,
                          'user ${p['userId']}',
                          if (p['paymentRef'] != null) '${p['paymentRef']}',
                          if (p['invoiceNumber'] != null)
                            'invoice ${p['invoiceNumber']}',
                        ].join(' · '),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            p['amountPaise'] == null
                                ? ''
                                : _inr(p['amountPaise'] as num),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text('${p['status']}'),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
