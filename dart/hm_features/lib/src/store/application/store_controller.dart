import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../data/checkout.dart';
import '../domain/store_models.dart';

final checkoutProvider = Provider<CheckoutPort>((ref) => createCheckout());

final catalogueProvider = FutureProvider<StoreCatalogue>((ref) async {
  final json = await ref.watch(hmApiProvider).listProducts();
  return StoreCatalogue.fromJson(json);
});

final subscriptionProvider = FutureProvider<SubscriptionView>((ref) async {
  final json = await ref.watch(hmApiProvider).mySubscription();
  return SubscriptionView.fromJson(json);
});

/// Invoice id by purchase id, so each receipt can open its GST invoice.
final invoiceIdsProvider = FutureProvider<Map<String, String>>((ref) async {
  final json = await ref.watch(hmApiProvider).myInvoices();
  return {
    for (final i in (json['items'] as List? ?? const []))
      '${(i as Map)['purchaseId']}': '${i['id']}',
  };
});

/// True when the signed-in user has Pro right now (server truth).
final isProProvider = Provider<bool>(
  (ref) => ref.watch(subscriptionProvider).value?.isPro ?? false,
);

/// What the learner picked on the Pro screen: a plan (null means the screen's default) and the auto-renew switch.
/// Auto-renew starts on; turning it off buys the same length prepaid, once.
@immutable
class PlanChoice {
  const PlanChoice({this.planKey, this.autoRenew = true});
  final String? planKey;
  final bool autoRenew;
}

class PlanChoiceController extends Notifier<PlanChoice> {
  @override
  PlanChoice build() => const PlanChoice();

  void pick(String planKey) =>
      state = PlanChoice(planKey: planKey, autoRenew: state.autoRenew);

  void setAutoRenew(bool on) =>
      state = PlanChoice(planKey: state.planKey, autoRenew: on);
}

final planChoiceProvider =
    NotifierProvider.autoDispose<PlanChoiceController, PlanChoice>(
      PlanChoiceController.new,
    );

sealed class BuyOutcome {
  const BuyOutcome();
}

class BuyPaid extends BuyOutcome {
  const BuyPaid(this.subscription, {this.processing = false});
  final SubscriptionView subscription;

  /// The auto-renew mandate is set up; the first charge is confirmed by Razorpay shortly.
  final bool processing;
}

class BuyCancelled extends BuyOutcome {
  const BuyCancelled([this.message]);
  final String? message;
}

class BuyFailed extends BuyOutcome {
  const BuyFailed(this.message);
  final String message;
}

/// One purchase at a time: server order -> Razorpay Checkout -> server verifies the signature and grants.
class BuyController extends Notifier<String?> {
  /// The product id being bought, or null.
  @override
  String? build() => null;

  /// [confirmMandate] shows the server's e-mandate terms before an auto-renewing plan opens Checkout; false stops.
  Future<BuyOutcome> buy(
    ProductView product, {
    Future<bool> Function(String terms)? confirmMandate,
  }) async {
    if (state != null) return const BuyCancelled();
    state = product.id;
    final api = ref.read(hmApiProvider);
    final checkout = ref.read(checkoutProvider);
    try {
      final Map<String, dynamic> result;
      if (product.recurring) {
        final sub = await api.createSubscription(product.id);
        final ok =
            confirmMandate == null ||
            await confirmMandate('${sub['mandateTerms']}');
        if (!ok) return const BuyCancelled();
        final success = await checkout.pay(
          keyId: '${sub['keyId']}',
          subscriptionId: '${sub['subscriptionId']}',
          name: '${sub['name']}',
          description: '${sub['description']}',
          email: sub['prefillEmail'] as String?,
        );
        result = await api.verifySubscription(
          '${sub['id']}',
          paymentId: success.paymentId,
          signature: success.signature,
        );
      } else {
        final order = await api.createOrder(product.id);
        final success = await checkout.pay(
          keyId: '${order['keyId']}',
          orderId: '${order['orderId']}',
          amountPaise: (order['amountPaise'] as num).toInt(),
          name: '${order['name']}',
          description: '${order['description']}',
          email: order['prefillEmail'] as String?,
        );
        result = await api.verifyPayment(
          success.orderId ?? '${order['orderId']}',
          paymentId: success.paymentId,
          signature: success.signature,
        );
      }
      ref.invalidate(subscriptionProvider);
      return BuyPaid(
        SubscriptionView.fromJson(
          Map<String, dynamic>.from(result['subscription'] as Map),
        ),
        processing: result['status'] == 'processing',
      );
    } on CheckoutCancelled catch (e) {
      return BuyCancelled(e.message);
    } on HmApiException catch (e) {
      return BuyFailed(e.message);
    } on Object {
      return const BuyFailed(
        'Something went wrong. If money was taken, it shows in Receipts '
        'within a few minutes, or it is refunded.',
      );
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// One tap: no further charges. The time already paid for stays. Returns an error message, or null.
  Future<String?> stopAutoRenew(String id) async {
    try {
      await ref.read(hmApiProvider).cancelSubscription(id);
      ref.invalidate(subscriptionProvider);
      return null;
    } on HmApiException catch (e) {
      return e.message;
    } on Object {
      return 'Could not stop auto-renew. Please try again.';
    }
  }
}

final buyControllerProvider = NotifierProvider<BuyController, String?>(
  BuyController.new,
);
