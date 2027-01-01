import 'package:injectable/injectable.dart';
import '../repositories/event_store_repository.dart';

@lazySingleton
class CancelEventOrderUseCase {
  final EventStoreRepository _repository;
  const CancelEventOrderUseCase(this._repository);

  Future<void> call(int memberId, int orderId) => _repository.cancelOrder(memberId, orderId);
}
