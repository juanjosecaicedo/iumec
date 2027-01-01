import 'package:injectable/injectable.dart';
import '../entities/event_store/member_purchase.dart';
import '../entities/event_store/new_event_order.dart';
import '../repositories/event_store_repository.dart';

@lazySingleton
class CreateEventOrderUseCase {
  final EventStoreRepository _repository;
  const CreateEventOrderUseCase(this._repository);

  Future<MemberPurchase> call(int memberId, NewEventOrder order) => _repository.createOrder(memberId, order);
}
