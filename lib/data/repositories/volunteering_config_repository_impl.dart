import 'package:injectable/injectable.dart';
import '../../domain/entities/volunteering_config.dart';
import '../../domain/repositories/volunteering_config_repository.dart';
import '../sources/remote/volunteering_config_remote_data_source.dart';

@LazySingleton(as: VolunteeringConfigRepository)
class VolunteeringConfigRepositoryImpl implements VolunteeringConfigRepository {
  final VolunteeringConfigRemoteDataSource _remote;
  const VolunteeringConfigRepositoryImpl(this._remote);

  @override
  Future<VolunteeringConfig> getVolunteeringConfig() =>
      _remote.getVolunteeringConfig();
}
