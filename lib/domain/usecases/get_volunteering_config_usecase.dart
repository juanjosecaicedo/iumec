import 'package:injectable/injectable.dart';
import '../entities/volunteering_config.dart';
import '../repositories/volunteering_config_repository.dart';

@lazySingleton
class GetVolunteeringConfigUseCase {
  final VolunteeringConfigRepository _repository;
  const GetVolunteeringConfigUseCase(this._repository);

  Future<VolunteeringConfig> call() => _repository.getVolunteeringConfig();
}
