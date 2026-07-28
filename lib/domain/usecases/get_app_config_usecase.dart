import '../entities/app_config.dart';
import '../repositories/app_config_repository.dart';

class GetAppConfigUseCase {
  final AppConfigRepository _repository;
  const GetAppConfigUseCase(this._repository);

  Future<AppConfig> call() => _repository.getAppConfig();
}
