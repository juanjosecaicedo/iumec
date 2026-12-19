import 'package:injectable/injectable.dart';
import '../entities/prayer_request_update.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class GetPrayerUpdatesUseCase {
  final PrayerWallRepository _repository;
  const GetPrayerUpdatesUseCase(this._repository);

  Future<List<PrayerRequestUpdate>> call(int id, int memberId) => _repository.getUpdates(id, memberId);
}
