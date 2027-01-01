import '../../domain/entities/event_store/delivery_method.dart';
import '../../domain/entities/event_store/event_store.dart';
import '../../domain/entities/event_store/member_purchase.dart';
import '../../domain/entities/event_store/new_event_order.dart';

typedef Json = Map<String, dynamic>;

int _int(dynamic raw) => raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}') ?? 0;
double _money(dynamic raw) => raw is num ? raw.toDouble() : double.tryParse('${raw ?? ''}') ?? 0;
String? _str(dynamic raw) => raw == null || '$raw'.isEmpty ? null : '$raw';
DateTime? _date(dynamic raw) => raw == null ? null : DateTime.tryParse('$raw');
List<Json> _list(dynamic raw) => (raw as List<dynamic>? ?? const []).whereType<Json>().toList();

/// Parses the store of an event and the orders of a member.
abstract final class EventStoreModels {
  static EventStore? store(Json body) {
    final data = body['data'];
    if (data is! Json) return null;
    final attributes = data['attributes'] as Json;
    return EventStore(
      id: _int(data['id']),
      orderDeadline: _date(attributes['order_deadline']),
      items: _list(attributes['items']).map(_item).toList(),
      deliveryMethods: _list(attributes['delivery_methods']).map(_method).toList(),
    );
  }

  static List<MemberPurchase> purchases(Json body) => _list(body['data']).map(purchase).toList();

  static MemberPurchase purchase(Json json) {
    final a = json['attributes'] as Json;
    return MemberPurchase(
      id: '${json['id']}',
      orderId: a['order_id'] == null ? null : _int(a['order_id']),
      code: _str(a['code']),
      canCancel: a['can_cancel'] == true,
      status: PurchaseStatus.values.asNameMap()[a['status']] ?? PurchaseStatus.delivered,
      eventTitle: _str(a['event_title']) ?? '',
      total: _money(a['total']),
      paidAmount: _money(a['paid_amount']),
      balance: _money(a['balance']),
      isShipping: a['delivery_type'] == 'shipping',
      deliveryName: _str(a['delivery_name']),
      deliveryAddress: _str(a['delivery_address']),
      deliveryInstructions: _str(a['delivery_instructions']),
      pickupUntil: _date(a['pickup_until']),
      lines: [
        for (final line in _list(a['lines']))
          PurchaseLine(itemName: _str(line['item_name']) ?? '', variantName: _str(line['variant_name']), quantity: _int(line['quantity'])),
      ],
    );
  }

  static Json order(int memberId, NewEventOrder order) => {
        'member_id': memberId,
        'event_collection_id': order.storeId,
        'delivery_method_id': order.deliveryMethodId,
        'lines': [for (final line in order.lines) {'variant_id': line.variant.id, 'quantity': line.quantity}],
        'address': order.address,
        'phone': order.phone,
        'notes': order.notes,
      };

  static StoreItem _item(Json json) => StoreItem(
        id: _int(json['id']),
        name: _str(json['name']) ?? '',
        description: _str(json['description']),
        price: _money(json['price']),
        imageUrl: _str(json['image_url']),
        isLowStock: json['is_low_stock'] == true,
        variants: [
          for (final variant in _list(json['variants']))
            StoreVariant(id: _int(variant['id']), name: _str(variant['name']), stock: _int(variant['stock'])),
        ],
      );

  static DeliveryMethod _method(Json json) => DeliveryMethod(
        id: _int(json['id']),
        isShipping: json['type'] == 'shipping',
        name: _str(json['name']) ?? '',
        address: _str(json['address']),
        instructions: _str(json['instructions']),
        cost: _money(json['cost']),
      );
}
