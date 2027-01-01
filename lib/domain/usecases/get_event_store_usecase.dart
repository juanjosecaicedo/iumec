import 'package:injectable/injectable.dart';
import '../entities/event_store/event_store.dart';
import '../repositories/event_store_repository.dart';

@lazySingleton
class GetEventStoreUseCase {
  final EventStoreRepository _repository;
  const GetEventStoreUseCase(this._repository);

  Future<EventStore?> call(int eventId, {int? memberId}) => _repository.getStore(eventId, memberId: memberId);
}
