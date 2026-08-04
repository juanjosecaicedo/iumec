import '../entities/volunteering_config.dart';

abstract class VolunteeringConfigRepository {
  Future<VolunteeringConfig> getVolunteeringConfig();
}
