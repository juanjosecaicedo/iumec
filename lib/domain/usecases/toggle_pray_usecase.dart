import 'package:injectable/injectable.dart';
import '../entities/prayer_request.dart';
import '../repositories/prayer_request_repository.dart';

@lazySingleton
class TogglePrayUseCase {
  final PrayerRequestRepository _repository;
  const TogglePrayUseCase(this._repository);

  Future<PrayerRequest> call({
    required int id,
    required int memberId,
  }) => _repository.togglePray(id: id, memberId: memberId);
}
