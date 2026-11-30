import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

const _terms =
    'You authorise HeyMey Technologies to charge Rs 149 (GST included) every month through UPI Autopay or your card until you stop it.';

Map<String, dynamic> _sub({required bool stopped}) => {
  'plan': 'pro',
  'proUntil': '2026-12-30T06:00:00.000Z',
  'addonUntil': null,
  'sparks': 0,
  'purchases': <Object>[],
  'preDebitNotice':
      'Your bank sends a pre-debit notice 24 hours before each charge.',
  'autopay': [
    {
      'id': 'sub-1',
      'productId': 'pro_sub_1m',
      'title': 'Pro monthly, auto-renew',
      'status': 'active',
      'amountPaise': 14900,
      'currentPeriodEnd': '2026-12-30T06:00:00.000Z',
      'nextChargeAt': stopped ? null : '2026-12-30T06:00:00.000Z',
      'cancelAtCycleEnd': stopped,
      'canCancel': !stopped,
    },
  ],
};

class _FakeApi implements HmApi {
  final calls = <String>[];
  bool stopped = false;

  @override
  Future<Map<String, dynamic>> mySubscription() async => _sub(stopped: stopped);

  @override
  Future<Map<String, dynamic>> myInvoices() async => {'items': <Object>[]};

  @override
  Future<Map<String, dynamic>> listProducts() async => {
    'items': [
      {
        'id': 'pro_sub_1m',
        'kind': 'pro_sub',
        'title': 'Pro monthly, auto-renew',
        'description': 'Everything in Pro.',
        'pricePaise': 14900,
        'days': 30,
        'sparks': null,
        'badge': null,
        'recurring': true,
      },
    ],
    'currency': 'INR',
    'gstNote': 'Prices include 18% GST.',
    'live': false,
  };

  @override
  Future<Map<String, dynamic>> createSubscription(String productId) async {
    calls.add('create:$productId');
    return {
      'id': 'sub-1',
      'subscriptionId': 'sub_rzp_1',
      'productId': productId,
      'amountPaise': 14900,
      'currency': 'INR',
      'keyId': 'rzp_test_x',
      'name': 'HeyMey',
      'description': 'Pro monthly, auto-renew',
      'prefillEmail': 'a@example.test',
      'mandateTerms': _terms,
    };
  }

  @override
  Future<Map<String, dynamic>> verifySubscription(
    String id, {
    required String paymentId,
    required String signature,
  }) async {
    calls.add('verify:$id:$paymentId');
    return {'status': 'paid', 'subscription': _sub(stopped: false)};
  }

  @override
  Future<Map<String, dynamic>> cancelSubscription(String id) async {
    calls.add('cancel:$id');
    stopped = true;
    return _sub(stopped: true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeCheckout implements CheckoutPort {
  final opened = <String?>[];

  @override
  Future<CheckoutSuccess> pay({
    required String keyId,
    String? orderId,
    String? subscriptionId,
    int? amountPaise,
    required String name,
    required String description,
    String? email,
  }) async {
    opened.add(subscriptionId);
    return CheckoutSuccess(
      paymentId: 'pay_1',
      signature: 'sig',
      subscriptionId: subscriptionId,
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeApi api,
  Widget home, {
  CheckoutPort? checkout,
}) async {
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        hmApiProvider.overrideWithValue(api),
        if (checkout != null) checkoutProvider.overrideWithValue(checkout),
      ],
      child: MaterialApp(theme: HmTheme.light(), home: home),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Plan and receipts shows the next charge, the pre-debit notice, and stops auto-renew in one confirmed tap',
    (tester) async {
      final api = _FakeApi();
      await _pump(tester, api, const ReceiptsScreen());
      expect(find.text('Next charge ₹149 on 30 Dec 2026.'), findsOneWidget);
      expect(find.textContaining('pre-debit notice'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stop-autopay-sub-1')));
      await tester.pumpAndSettle();
      expect(
        api.calls,
        isEmpty,
        reason: 'nothing is sent before the confirmation',
      );
      await tester.tap(find.byKey(const Key('stop-autopay-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls, ['cancel:sub-1']);
      expect(find.byKey(const Key('stop-autopay-sub-1')), findsNothing);
      expect(
        find.text(
          'Auto-renew stopped. Pro you paid for stays until 30 Dec 2026.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'an auto-renewing plan shows the mandate terms first; Not now opens no checkout',
    (tester) async {
      final api = _FakeApi();
      final checkout = _FakeCheckout();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (_) async => null,
      );
      await _pump(tester, api, const StoreScreen(), checkout: checkout);
      await tester.scrollUntilVisible(
        find.byKey(const Key('plan-pro_sub_1m')),
        200,
      );
      await tester.tap(find.byKey(const Key('plan-pro_sub_1m')));
      await _settle(tester);
      expect(find.text(_terms), findsOneWidget);
      await tester.tap(find.byKey(const Key('mandate-not-now')));
      await _settle(tester);
      expect(checkout.opened, isEmpty);

      await tester.tap(find.byKey(const Key('plan-pro_sub_1m')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('mandate-agree')));
      await _settle(tester);
      expect(checkout.opened, ['sub_rzp_1']);
      expect(api.calls.last, 'verify:sub-1:pay_1');
      await _settle(tester);
      expect(find.text('Pro is on'), findsOneWidget);
    },
  );
}

/// A purchase shows a spinner while it runs, so pumpAndSettle would never settle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
