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

sealed class BuyOutcome {
  const BuyOutcome();
}

class BuyPaid extends BuyOutcome {
  const BuyPaid(this.subscription);
  final SubscriptionView subscription;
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

  Future<BuyOutcome> buy(ProductView product) async {
    if (state != null) return const BuyCancelled();
    state = product.id;
    final api = ref.read(hmApiProvider);
    try {
      final order = await api.createOrder(product.id);
      final success = await ref
          .read(checkoutProvider)
          .pay(
            keyId: '${order['keyId']}',
            orderId: '${order['orderId']}',
            amountPaise: (order['amountPaise'] as num).toInt(),
            name: '${order['name']}',
            description: '${order['description']}',
            email: order['prefillEmail'] as String?,
          );
      final result = await api.verifyPayment(
        success.orderId,
        paymentId: success.paymentId,
        signature: success.signature,
      );
      ref.invalidate(subscriptionProvider);
      return BuyPaid(
        SubscriptionView.fromJson(
          Map<String, dynamic>.from(result['subscription'] as Map),
        ),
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
}

final buyControllerProvider = NotifierProvider<BuyController, String?>(
  BuyController.new,
);
