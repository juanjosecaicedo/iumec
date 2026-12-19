import 'package:injectable/injectable.dart';
import '../entities/prayer_encouragement.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class PostPrayerEncouragementUseCase {
  final PrayerWallRepository _repository;
  const PostPrayerEncouragementUseCase(this._repository);

  Future<PrayerEncouragement> call(int id, int memberId, String body) => _repository.postEncouragement(id, memberId, body);
}
