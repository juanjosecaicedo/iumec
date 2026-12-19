import 'package:injectable/injectable.dart';
import '../entities/prayer_encouragement.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class GetPrayerEncouragementsUseCase {
  final PrayerWallRepository _repository;
  const GetPrayerEncouragementsUseCase(this._repository);

  Future<List<PrayerEncouragement>> call(int id, int memberId) => _repository.getEncouragements(id, memberId);
}
