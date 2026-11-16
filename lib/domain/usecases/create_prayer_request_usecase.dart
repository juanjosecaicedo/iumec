import 'package:injectable/injectable.dart';
import '../entities/create_prayer_request_params.dart';
import '../entities/prayer_request.dart';
import '../repositories/prayer_request_repository.dart';

@lazySingleton
class CreatePrayerRequestUseCase {
  final PrayerRequestRepository _repository;
  const CreatePrayerRequestUseCase(this._repository);

  Future<PrayerRequest> call(CreatePrayerRequestParams params) =>
      _repository.createPrayerRequest(params);
}
