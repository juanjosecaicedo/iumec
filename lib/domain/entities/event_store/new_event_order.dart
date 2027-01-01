import 'cart_line.dart';

/// Items a member sets aside, to pay when they receive them.
class NewEventOrder {
  final int storeId;
  final int deliveryMethodId;
  final List<CartLine> lines;
  final String? address;
  final String? phone;
  final String? notes;

  const NewEventOrder({
    required this.storeId,
    required this.deliveryMethodId,
    required this.lines,
    this.address,
    this.phone,
    this.notes,
  });
}
