import 'package:injectable/injectable.dart';
import '../entities/prayer_request.dart';
import '../repositories/prayer_wall_repository.dart';

@lazySingleton
class ArchivePrayerRequestUseCase {
  final PrayerWallRepository _repository;
  const ArchivePrayerRequestUseCase(this._repository);

  Future<PrayerRequest> call(int id, int memberId) => _repository.archive(id, memberId);
}
