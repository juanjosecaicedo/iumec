import 'delivery_method.dart';

/// What an event sells in the app: its items and how they are handed over.
class EventStore {
  final int id;

  /// Last day to set items aside and to pick them up.
  final DateTime? orderDeadline;
  final List<StoreItem> items;
  final List<DeliveryMethod> deliveryMethods;

  const EventStore({required this.id, this.orderDeadline, this.items = const [], this.deliveryMethods = const []});
}

class StoreItem {
  final int id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isLowStock;
  final List<StoreVariant> variants;

  const StoreItem({
    required this.id,
    required this.name,
    required this.price,
    required this.variants,
    this.description,
    this.imageUrl,
    this.isLowStock = false,
  });

  int get stock => variants.fold(0, (sum, variant) => sum + variant.stock);

  /// Has sizes, colours or flavours to choose from.
  bool get hasOptions => variants.any((variant) => variant.name != null);
}

class StoreVariant {
  final int id;
  final String? name;
  final int stock;

  const StoreVariant({required this.id, required this.stock, this.name});
}
