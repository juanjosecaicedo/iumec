import 'event_store.dart';

/// Something the member chose but has not set aside yet.
class CartLine {
  final StoreItem item;
  final StoreVariant variant;
  final int quantity;

  const CartLine({required this.item, required this.variant, required this.quantity});

  double get total => item.price * quantity;
  String get title => variant.name == null ? item.name : '${item.name}, ${variant.name}';
}
