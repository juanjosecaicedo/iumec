enum PurchaseStatus { reserved, debt, sent, delivered, cancelled, expired }

/// Something the member set aside in the app or bought at the counter.
class MemberPurchase {
  final String id;

  /// Only for orders made in the app; it cancels them.
  final int? orderId;
  final String? code;
  final bool canCancel;
  final PurchaseStatus status;
  final String eventTitle;
  final double total;
  final double paidAmount;
  final double balance;
  final bool isShipping;
  final String? deliveryName;
  final String? deliveryAddress;
  final String? deliveryInstructions;
  final DateTime? pickupUntil;
  final List<PurchaseLine> lines;

  const MemberPurchase({
    required this.id,
    required this.status,
    required this.eventTitle,
    required this.total,
    this.orderId,
    this.code,
    this.canCancel = false,
    this.paidAmount = 0,
    this.balance = 0,
    this.isShipping = false,
    this.deliveryName,
    this.deliveryAddress,
    this.deliveryInstructions,
    this.pickupUntil,
    this.lines = const [],
  });

  /// "2 Camiseta L, 1 Libreta"
  String get summary => lines.map((line) => line.label).join(', ');
}

class PurchaseLine {
  final String itemName;
  final String? variantName;
  final int quantity;

  const PurchaseLine({required this.itemName, required this.quantity, this.variantName});

  String get label => [quantity, itemName, ?variantName].join(' ');
}
