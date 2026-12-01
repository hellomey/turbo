import 'package:flutter/services.dart';
import '../../common/feedback.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/pro_progress.dart';
import '../application/store_controller.dart';
import '../domain/store_models.dart';
import 'cosmetics_screen.dart';

/// What Pro adds. Plain facts, no pressure words (dark-pattern guidelines 2023).
const proBenefits = [
  (Icons.all_inclusive_rounded, 'Unlimited practice and full mock tests'),
  (Icons.insights_rounded, 'Full Sunday Report and readiness trend'),
  (Icons.psychology_alt_rounded, 'AI doubt help'),
  (Icons.download_for_offline_rounded, 'Offline study packs'),
  (Icons.bar_chart_rounded, 'Detailed study statistics'),
];

/// Pro, Exam Pass and Sparks (plan v2 Phase 1). Prices are GST-included and come from the server.
class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key, this.onOpenReceipts});

  final VoidCallback? onOpenReceipts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueProvider);
    final sub = ref.watch(subscriptionProvider).value;
    return HmScreen(
      title: 'HeyMey Pro',
      actions: [
        if (onOpenReceipts != null)
          TextButton(onPressed: onOpenReceipts, child: const Text('Receipts')),
      ],
      body: catalogue.when(
        loading: () => const HmSkeletonList(label: 'Loading plans'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(catalogueProvider),
        ),
        data: (c) => _StoreBody(catalogue: c, subscription: sub),
      ),
    );
  }
}

class _StoreBody extends ConsumerWidget {
  const _StoreBody({required this.catalogue, required this.subscription});

  final StoreCatalogue catalogue;
  final SubscriptionView? subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final pro = catalogue.products
        .where((x) => x.isPro && !x.recurring)
        .toList();
    final renewing = catalogue.products.where((x) => x.recurring).toList();
    final sparks = catalogue.products.where((x) => x.kind == 'sparks').toList();
    final buying = ref.watch(buyControllerProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.md,
        HmSpace.lg,
        HmSpace.xxl,
      ),
      children: [
        if (!catalogue.live)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: HmCard(
              color: HmTint.amber,
              child: Text(
                'Test mode: payments here use Razorpay test cards and no real '
                'money moves.',
                style: text.bodyMedium,
              ),
            ),
          ),
        _ProHero(subscription: subscription),
        const SizedBox(height: HmSpace.md),
        const _YourProgress(),
        const SizedBox(height: HmSpace.md),
        const _WhatChanges(),
        const SizedBox(height: HmSpace.lg),
        if (pro.isNotEmpty) ...[
          Text('Choose a plan', style: text.titleLarge),
          const SizedBox(height: HmSpace.xs),
          Text(
            'Pay once. These never renew on their own, so there is nothing '
            'to cancel.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.md),
        ],
        for (final product in pro) ...[
          _PlanTile(
            product: product,
            busy: buying == product.id,
            enabled: buying == null,
          ),
          const SizedBox(height: HmSpace.sm),
        ],
        if (renewing.isNotEmpty) ...[
          const SizedBox(height: HmSpace.lg),
          Text('Or auto-renew', style: text.titleLarge),
          const SizedBox(height: HmSpace.xs),
          Text(
            'Renews by UPI Autopay or card until you stop it. Your bank sends '
            'a notice before each charge. Stop any time in Plan and receipts; '
            'the time you paid for stays.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.md),
          for (final product in renewing) ...[
            _PlanTile(
              product: product,
              busy: buying == product.id,
              enabled: buying == null,
            ),
            const SizedBox(height: HmSpace.sm),
          ],
        ],
        const SizedBox(height: HmSpace.lg),
        Row(
          children: [
            Expanded(child: Text('Sparks', style: text.titleLarge)),
            if (subscription != null)
              HmTag(
                label: '${subscription!.sparks} Sparks',
                icon: Icons.auto_awesome_rounded,
              ),
          ],
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Sparks buy avatar frames, themes and Map skins. They never win '
          'prizes and cannot be cashed out.',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.md),
        Row(
          children: [
            for (final s in sparks)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: HmSpace.xs),
                  child: _SparksTile(
                    product: s,
                    busy: buying == s.id,
                    enabled: buying == null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: HmSpace.md),
        HmSecondaryButton(
          key: const Key('open-cosmetics'),
          label: 'Browse skins and frames',
          icon: Icons.palette_outlined,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CosmeticsScreen()),
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        Text(
          '${catalogue.gstNote} Payments are processed by Razorpay. '
          'One-time plans end on their own. Auto-renew runs until you stop '
          'it, and the time you paid for stays. Refunds: heymey.app/refunds',
          key: const Key('pro-terms'),
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
      ],
    );
  }
}

/// Mey leads: what Pro is, in one line, with the learner's Pro status when they have it.
class _ProHero extends StatelessWidget {
  const _ProHero({required this.subscription});

  final SubscriptionView? subscription;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final until = subscription?.proUntil;
    final isPro = subscription?.isPro == true;
    return HmCard(
      key: const Key('pro-hero'),
      color: HmTint.amber,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HmMey(isPro ? HmPic.meyCheer : HmPic.meyHoldLamp, size: 96),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    isPro ? 'You have Pro' : 'Pro gives you more practice',
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  isPro && until != null
                      ? 'Until ${_date(until)}. Thank you for backing HeyMey.'
                      : 'Your lessons, Study Map and daily practice stay free. '
                            'Pro removes the limits when you need more.',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The learner's own numbers, so the choice is about their study, not ours.
class _YourProgress extends ConsumerWidget {
  const _YourProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final progress = ref.watch(proProgressProvider);
    return HmCard(
      key: const Key('pro-progress'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your study so far',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.md),
          switch (progress) {
            AsyncData(:final value) => Wrap(
              spacing: HmSpace.lg,
              runSpacing: HmSpace.md,
              children: [
                _Figure(
                  key: const Key('pro-progress-lamps'),
                  value: value.lampsLit == null
                      ? '-'
                      : (value.lampsTotal ?? 0) == 0
                      ? '${value.lampsLit}'
                      : '${value.lampsLit} of ${value.lampsTotal}',
                  label: 'lamps lit',
                ),
                _Figure(
                  key: const Key('pro-progress-hours'),
                  value: value.focusSecondsThisMonth == null
                      ? '-'
                      : _hours(value.focusSecondsThisMonth!),
                  label: 'focused this month',
                ),
                _Figure(
                  key: const Key('pro-progress-mocks'),
                  value: value.mocksDone == null ? '-' : '${value.mocksDone}',
                  label: value.mocksDone == 1
                      ? 'mock test done'
                      : 'mock tests done',
                ),
              ],
            ),
            AsyncError() => Text(
              'Your numbers could not load. The plans below still work.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            _ => const HmLoadingView(label: 'Loading your study numbers'),
          },
          if (progress.value?.isNew == true) ...[
            const SizedBox(height: HmSpace.md),
            const HmMeySays(
              key: Key('pro-new-learner'),
              pose: HmPic.meyThumbs,
              size: 64,
              text:
                  'You are just getting started. Use the free plan every day for two weeks first. '
                  'If you keep reaching the daily limits, Pro will be worth it then.',
            ),
          ],
        ],
      ),
    );
  }

  static String _hours(int seconds) {
    final m = seconds ~/ 60;
    if (m < 60) return '${m}m';
    return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';
  }
}

class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Semantics(
      label: value == '-' ? '$label: not loaded' : '$value $label',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: p.textMuted)),
          ],
        ),
      ),
    );
  }
}

/// What changes with Pro, set against what stays free. Plain facts only.
class _WhatChanges extends StatelessWidget {
  const _WhatChanges();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmCard(
      key: const Key('pro-what-changes'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What changes with Pro',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          for (final (icon, words) in proBenefits)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: p.primaryText),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(child: Text(words, style: text.bodyMedium)),
                ],
              ),
            ),
          const Divider(height: HmSpace.lg),
          Text(
            'Free, always: your Study Map, lessons, daily practice, focus timer and mates.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

Future<void> _buy(
  BuildContext context,
  WidgetRef ref,
  ProductView product,
) async {
  final outcome = await ref
      .read(buyControllerProvider.notifier)
      .buy(
        product,
        confirmMandate: (terms) async {
          if (!context.mounted) return false;
          final agreed = await showDialog<bool>(
            context: context,
            builder: (_) => _MandateDialog(terms: terms),
          );
          return agreed ?? false;
        },
      );
  if (!context.mounted) return;
  switch (outcome) {
    case BuyPaid(:final subscription, :final processing):
      await HapticFeedback.heavyImpact();
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _PaidDialog(
          product: product,
          subscription: subscription,
          processing: processing,
        ),
      );
    case BuyCancelled(:final message):
      if (message != null && message.isNotEmpty) {
        HmToast.of(
          context,
        ).show('Payment not completed. $message', kind: HmToastKind.warning);
      }
    case BuyFailed(:final message):
      HmToast.of(context).show(message, kind: HmToastKind.error);
  }
}

class _PlanTile extends ConsumerWidget {
  const _PlanTile({
    required this.product,
    required this.busy,
    required this.enabled,
  });

  final ProductView product;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmCard(
      key: Key('plan-${product.id}'),
      onTap: enabled ? () => _buy(context, ref, product) : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        product.title,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (product.badge != null) ...[
                      const SizedBox(width: HmSpace.sm),
                      HmTag(label: product.badge!),
                    ],
                  ],
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  product.description,
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: HmSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (busy)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              else
                Text(
                  product.price,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              if (product.perMonth != null)
                Text(product.perMonth!, style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _SparksTile extends ConsumerWidget {
  const _SparksTile({
    required this.product,
    required this.busy,
    required this.enabled,
  });

  final ProductView product;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return HmCard(
      key: Key('sparks-${product.id}'),
      color: HmTint.sky,
      onTap: enabled ? () => _buy(context, ref, product) : null,
      child: Column(
        children: [
          const HmPicture(HmPic.coin, width: 44, height: 44),
          const SizedBox(height: HmSpace.xs),
          Text(
            '${product.sparks}',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.xs),
          if (busy)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          else
            Text(product.price, style: text.labelLarge),
        ],
      ),
    );
  }
}

class _PaidDialog extends StatelessWidget {
  const _PaidDialog({
    required this.product,
    required this.subscription,
    this.processing = false,
  });

  final ProductView product;
  final SubscriptionView subscription;
  final bool processing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final until = subscription.proUntil;
    final (title, body) = switch (product) {
      _ when processing => (
        'Auto-renew is set up',
        'Razorpay is confirming the first payment. It shows in Plan and '
            'receipts within a few minutes.',
      ),
      ProductView(kind: 'track_addon') => (
        'Extra tracks are on',
        'Pro features now cover your other tracks too. Your receipt is in '
            'Receipts.',
      ),
      ProductView(isPro: true) when until != null => (
        'Pro is on',
        'Enjoy everything in Pro until ${_date(until)}. Your receipt is in '
            'Receipts.',
      ),
      _ => (
        '${product.sparks} Sparks added',
        'Your balance is ${subscription.sparks} Sparks. Your receipt is in '
            'Receipts.',
      ),
    };
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(HmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HmMey(HmPic.meyWow, size: 140),
            const SizedBox(height: HmSpace.md),
            Text(
              title,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HmSpace.xs),
            Text(body, textAlign: TextAlign.center, style: text.bodyMedium),
            const SizedBox(height: HmSpace.lg),
            HmChunkyButton(
              label: 'Back to studying',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The e-mandate terms from the server, shown before Checkout opens. "Not now" is as easy as agreeing.
class _MandateDialog extends StatelessWidget {
  const _MandateDialog({required this.terms});

  final String terms;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Auto-renew terms'),
      content: SingleChildScrollView(
        child: Text(
          terms,
          key: const Key('mandate-terms'),
          style: text.bodyMedium,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('mandate-not-now'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          key: const Key('mandate-agree'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Agree and continue'),
        ),
      ],
    );
  }
}

/// Auto-renewing plans on Plan and receipts: next charge, the pre-debit notice and a one-tap "Stop auto-renew".
class _AutopaySection extends ConsumerWidget {
  const _AutopaySection({required this.subscription});

  final SubscriptionView subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Auto-renew', style: text.titleLarge),
        const SizedBox(height: HmSpace.sm),
        for (final a in subscription.autopay)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm),
            child: HmCard(
              key: Key('autopay-${a.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          a.title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(rupees(a.amountPaise), style: text.titleMedium),
                    ],
                  ),
                  const SizedBox(height: HmSpace.xs),
                  Text(_autopayLine(a), style: text.bodyMedium),
                  if (a.canCancel) ...[
                    const SizedBox(height: HmSpace.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        key: Key('stop-autopay-${a.id}'),
                        onPressed: () => _stop(context, ref, a),
                        child: const Text('Stop auto-renew'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (subscription.preDebitNotice.isNotEmpty)
          Text(
            subscription.preDebitNotice,
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
      ],
    );
  }

  static String _autopayLine(AutopayView a) {
    final next = a.nextChargeAt;
    final end = a.currentPeriodEnd;
    return switch (a.status) {
      'active' || 'authenticated' when next != null =>
        'Next charge ${rupees(a.amountPaise)} on ${_date(next)}.',
      'halted' || 'pending' =>
        'The last charge did not go through. Razorpay will try again; you '
            'can also stop auto-renew.',
      'cancelled' || 'completed' || 'expired' => 'Auto-renew has ended.',
      _ when a.cancelAtCycleEnd && end != null =>
        'Auto-renew stopped. Pro you paid for stays until ${_date(end)}.',
      _ when !a.canCancel => 'Auto-renew stopped. No further charges.',
      _ => 'Auto-renew is on.',
    };
  }

  static Future<void> _stop(
    BuildContext context,
    WidgetRef ref,
    AutopayView a,
  ) async {
    final messenger = HmToast.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Stop auto-renew?'),
        content: const Text(
          'There will be no further charges. The time you have paid for stays.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            key: const Key('stop-autopay-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Stop auto-renew'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final error = await ref
        .read(buyControllerProvider.notifier)
        .stopAutoRenew(a.id);
    messenger.show(error ?? 'Auto-renew stopped. No further charges.');
  }
}

/// My plan and receipts.
class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionProvider);
    final invoiceIds = ref.watch(invoiceIdsProvider).value ?? const {};
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Plan and receipts',
      body: sub.when(
        loading: () => const HmSkeletonList(label: 'Loading receipts'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(subscriptionProvider),
        ),
        data: (s) => ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            HmCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  s.isPro
                      ? Icons.workspace_premium_rounded
                      : Icons.person_rounded,
                ),
                title: Text(s.isPro ? 'Pro' : 'Free plan'),
                subtitle: Text(
                  s.proUntil != null
                      ? s.autopay.any((a) => a.canCancel)
                            ? 'Until ${_date(s.proUntil!)}. Auto-renew is on.'
                            : 'Until ${_date(s.proUntil!)}. Does not renew on its own.'
                      : 'Everything you need to study every day.',
                ),
                trailing: Text('${s.sparks} Sparks', style: text.labelLarge),
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            if (s.autopay.isNotEmpty) ...[
              _AutopaySection(subscription: s),
              const SizedBox(height: HmSpace.lg),
            ],
            Text('Receipts', style: text.titleLarge),
            const SizedBox(height: HmSpace.sm),
            if (s.receipts.isEmpty)
              const HmEmptyView(
                title: 'No purchases yet',
                message:
                    'When you buy Pro or Sparks, the receipt appears here.',
              ),
            for (final r in s.receipts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(r.title),
                subtitle: Text(
                  [
                    _date(r.createdAt),
                    _status(r.status),
                    if (r.paymentRef != null) r.paymentRef!,
                  ].join(' · '),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      r.amountPaise == null ? '' : rupees(r.amountPaise!),
                      style: text.titleMedium,
                    ),
                    if (invoiceIds[r.id] != null)
                      TextButton(
                        key: Key('invoice-${r.id}'),
                        onPressed: () =>
                            _openInvoice(context, ref, invoiceIds[r.id]!),
                        child: const Text('Invoice'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Asks the server for a 10 minute signed link, then opens the printable invoice in the browser.
  static Future<void> _openInvoice(
    BuildContext context,
    WidgetRef ref,
    String invoiceId,
  ) async {
    final messenger = HmToast.of(context);
    try {
      final url = await ref.read(hmApiProvider).invoiceUrl(invoiceId);
      final opened = await ref.read(linkOpenerProvider).open(url);
      if (!opened) {
        messenger.show('Could not open the invoice.', kind: HmToastKind.error);
      }
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  static String _status(String s) => switch (s) {
    'paid' => 'Paid',
    'refunded' => 'Refunded',
    'failed' => 'Not completed',
    _ => 'Waiting for payment',
  };
}

/// The paywall (plan v2 §7): what Pro adds, the plan to pick, and an equal "Not now" (no confirm-shaming).
Future<void> showPaywall(
  BuildContext context, {
  required String reason,
  required VoidCallback onSeePlans,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (sheet) {
    final text = Theme.of(sheet).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(HmSpace.lg, 0, HmSpace.lg, HmSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HmMey(HmPic.meyThink, size: 110),
          const SizedBox(height: HmSpace.sm),
          Text(reason, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: HmSpace.md),
          for (final (icon, words) in proBenefits.take(3))
            ListTile(dense: true, leading: Icon(icon), title: Text(words)),
          const SizedBox(height: HmSpace.md),
          HmChunkyButton(
            key: const Key('paywall-plans'),
            label: 'See Pro plans',
            onPressed: () {
              Navigator.of(sheet).pop();
              onSeePlans();
            },
          ),
          const SizedBox(height: HmSpace.sm),
          HmChunkyButton(
            key: const Key('paywall-not-now'),
            label: 'Not now',
            tone: HmButtonTone.secondary,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
        ],
      ),
    );
  },
);
