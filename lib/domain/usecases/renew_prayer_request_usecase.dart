import 'package:injectable/injectable.dart';
import '../entities/prayer_request.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class RenewPrayerRequestUseCase {
  final PrayerWallRepository _repository;
  const RenewPrayerRequestUseCase(this._repository);

  Future<PrayerRequest> call(int id, int memberId) => _repository.renew(id, memberId);
}
