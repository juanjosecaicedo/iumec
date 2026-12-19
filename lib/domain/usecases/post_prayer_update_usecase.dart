import 'package:injectable/injectable.dart';
import '../entities/prayer_request_update.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class PostPrayerUpdateUseCase {
  final PrayerWallRepository _repository;
  const PostPrayerUpdateUseCase(this._repository);

  Future<PrayerRequestUpdate> call(int id, int memberId, String body) => _repository.postUpdate(id, memberId, body);
}
