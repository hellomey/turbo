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
  });

  final String id;

  /// pro | exam_pass | sparks
  final String kind;
  final String title;
  final String description;
  final int pricePaise;
  final int? days;
  final int? sparks;
  final String? badge;

  bool get isPro => kind == 'pro' || kind == 'exam_pass';

  /// "₹149" or "₹149.50".
  String get price => rupees(pricePaise);

  /// Honest per-month figure for longer Pro plans (no strike-through "was" prices).
  String? get perMonth {
    if (kind != 'pro' || days == null || days! <= 31) return null;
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
  });

  final bool isPro;
  final DateTime? proUntil;
  final int sparks;
  final List<ReceiptView> receipts;

  static SubscriptionView fromJson(Map<String, dynamic> j) => SubscriptionView(
    isPro: j['plan'] == 'pro',
    proUntil: DateTime.tryParse('${j['proUntil']}'),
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
