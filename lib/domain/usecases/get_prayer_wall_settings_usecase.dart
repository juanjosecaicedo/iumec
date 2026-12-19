import 'package:injectable/injectable.dart';
import '../entities/prayer_wall_settings.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class GetPrayerWallSettingsUseCase {
  final PrayerWallRepository _repository;
  const GetPrayerWallSettingsUseCase(this._repository);

  Future<PrayerWallSettings> call(int memberId) => _repository.getSettings(memberId);
}
