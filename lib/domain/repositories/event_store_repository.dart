import '../entities/event_store/event_store.dart';
import '../entities/event_store/member_purchase.dart';
import '../entities/event_store/new_event_order.dart';

abstract class EventStoreRepository {
  /// Null when the event sells nothing in the app.
  Future<EventStore?> getStore(int eventId, {int? memberId});
  Future<MemberPurchase> createOrder(int memberId, NewEventOrder order);
  Future<List<MemberPurchase>> getPurchases(int memberId);
  Future<void> cancelOrder(int memberId, int orderId);
}
