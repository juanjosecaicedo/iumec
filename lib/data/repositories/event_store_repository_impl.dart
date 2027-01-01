import 'package:injectable/injectable.dart';
import '../../domain/entities/event_store/event_store.dart';
import '../../domain/entities/event_store/member_purchase.dart';
import '../../domain/entities/event_store/new_event_order.dart';
import '../../domain/repositories/event_store_repository.dart';
import '../models/event_store_models.dart';
import '../sources/remote/event_store_remote_data_source.dart';

@LazySingleton(as: EventStoreRepository)
class EventStoreRepositoryImpl implements EventStoreRepository {
  final EventStoreRemoteDataSource _remote;
  const EventStoreRepositoryImpl(this._remote);

  @override
  Future<EventStore?> getStore(int eventId, {int? memberId}) async =>
      EventStoreModels.store(await _remote.store(eventId, memberId));

  @override
  Future<MemberPurchase> createOrder(int memberId, NewEventOrder order) async {
    final body = await _remote.create(EventStoreModels.order(memberId, order));
    return EventStoreModels.purchase(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<MemberPurchase>> getPurchases(int memberId) async =>
      EventStoreModels.purchases(await _remote.purchases(memberId));

  @override
  Future<void> cancelOrder(int memberId, int orderId) => _remote.cancel(memberId, orderId);
}
