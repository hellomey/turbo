import 'package:flutter/foundation.dart';

@immutable
class ProductView {
  const ProductView({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.pricePaise,
    this.days,
    this.sparks,
    this.badge,
    this.recurring = false,
  });

  final String id;

  /// pro | exam_pass | sparks | pro_sub | track_addon
  final String kind;
  final String title;
  final String description;
  final int pricePaise;
  final int? days;
  final int? sparks;
  final String? badge;

  /// Auto-renews by UPI Autopay or card until stopped (Razorpay subscription).
  final bool recurring;

  bool get isPro => kind == 'pro' || kind == 'exam_pass' || kind == 'pro_sub';

  /// "₹149" or "₹149.50".
  String get price => rupees(pricePaise);

  /// Honest per-month figure for longer Pro plans (no strike-through "was" prices).
  String? get perMonth {
    if ((kind != 'pro' && kind != 'pro_sub') || days == null || days! <= 31) {
      return null;
    }
    final months = days! / 30;
    return '${rupees((pricePaise / months).round())} a month';
  }

  static ProductView fromJson(Map<String, dynamic> j) => ProductView(
    id: '${j['id']}',
    kind: '${j['kind']}',
    title: '${j['title']}',
    description: '${j['description']}',
    pricePaise: (j['pricePaise'] as num?)?.toInt() ?? 0,
    days: (j['days'] as num?)?.toInt(),
    sparks: (j['sparks'] as num?)?.toInt(),
    badge: j['badge'] as String?,
    recurring: j['recurring'] == true,
  );
}

String rupees(int paise) {
  final r = paise ~/ 100;
  final p = paise % 100;
  return p == 0 ? '₹$r' : '₹$r.${p.toString().padLeft(2, '0')}';
}

@immutable
class ReceiptView {
  const ReceiptView({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.amountPaise,
    this.paymentRef,
  });

  final String id;
  final String title;

  /// pending | paid | refunded | failed
  final String status;
  final DateTime createdAt;
  final int? amountPaise;
  final String? paymentRef;

  static ReceiptView fromJson(Map<String, dynamic> j) => ReceiptView(
    id: '${j['id']}',
    title: '${j['title']}',
    status: '${j['status']}',
    createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    amountPaise: (j['amountPaise'] as num?)?.toInt(),
    paymentRef: j['paymentRef'] as String?,
  );
}

@immutable
class SubscriptionView {
  const SubscriptionView({
    required this.isPro,
    required this.sparks,
    required this.receipts,
    this.proUntil,
    this.addonUntil,
    this.autopay = const [],
    this.preDebitNotice = '',
  });

  final bool isPro;
  final DateTime? proUntil;
  final DateTime? addonUntil;

  /// Auto-renewing plans that were set up (newest first).
  final List<AutopayView> autopay;

  /// RBI e-mandate pre-debit notice, shown under auto-renewing plans.
  final String preDebitNotice;
  final int sparks;
  final List<ReceiptView> receipts;

  static SubscriptionView fromJson(Map<String, dynamic> j) => SubscriptionView(
    isPro: j['plan'] == 'pro',
    proUntil: DateTime.tryParse('${j['proUntil']}'),
    addonUntil: DateTime.tryParse('${j['addonUntil']}'),
    preDebitNotice: '${j['preDebitNotice'] ?? ''}',
    autopay: [
      for (final a in (j['autopay'] as List? ?? const []))
        AutopayView.fromJson(Map<String, dynamic>.from(a as Map)),
    ],
    sparks: (j['sparks'] as num?)?.toInt() ?? 0,
    receipts: [
      for (final r in (j['purchases'] as List? ?? const []))
        ReceiptView.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
  );
}

@immutable
class StoreCatalogue {
  const StoreCatalogue({
    required this.products,
    required this.gstNote,
    required this.live,
  });

  final List<ProductView> products;
  final String gstNote;

  /// False while Razorpay runs in test mode. The screen says so plainly.
  final bool live;

  static StoreCatalogue fromJson(Map<String, dynamic> j) => StoreCatalogue(
    products: [
      for (final p in (j['items'] as List? ?? const []))
        ProductView.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
    gstNote: '${j['gstNote'] ?? ''}',
    live: j['live'] == true,
  );
}

/// One auto-renewing plan (Razorpay subscription with a UPI Autopay or card mandate).
@immutable
class AutopayView {
  const AutopayView({
    required this.id,
    required this.title,
    required this.status,
    required this.amountPaise,
    required this.canCancel,
    this.cancelAtCycleEnd = false,
    this.nextChargeAt,
    this.currentPeriodEnd,
  });

  final String id;
  final String title;

  /// authenticated | active | pending | halted | cancelled | completed | expired | paused
  final String status;
  final int amountPaise;

  /// Null once auto-renew is stopped or the mandate ended.
  final DateTime? nextChargeAt;
  final DateTime? currentPeriodEnd;

  /// Show "Stop auto-renew".
  final bool canCancel;

  /// Stopped by the learner; access already paid for runs to the period end.
  final bool cancelAtCycleEnd;

  static AutopayView fromJson(Map<String, dynamic> j) => AutopayView(
    id: '${j['id']}',
    title: '${j['title']}',
    status: '${j['status']}',
    amountPaise: (j['amountPaise'] as num?)?.toInt() ?? 0,
    nextChargeAt: DateTime.tryParse('${j['nextChargeAt']}'),
    currentPeriodEnd: DateTime.tryParse('${j['currentPeriodEnd']}'),
    canCancel: j['canCancel'] == true,
    cancelAtCycleEnd: j['cancelAtCycleEnd'] == true,
  );
}
