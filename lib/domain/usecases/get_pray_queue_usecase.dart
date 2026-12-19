import 'package:injectable/injectable.dart';
import '../entities/pray_queue.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class GetPrayQueueUseCase {
  final PrayerWallRepository _repository;
  const GetPrayQueueUseCase(this._repository);

  Future<PrayQueue> call(int memberId, {int limit = 20}) => _repository.getQueue(memberId, limit: limit);
}
