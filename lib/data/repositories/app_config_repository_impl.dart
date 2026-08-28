import 'package:injectable/injectable.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/repositories/app_config_repository.dart';
import '../sources/local/app_config_local_data_source.dart';
import '../sources/remote/app_config_remote_data_source.dart';

@LazySingleton(as: AppConfigRepository)
class AppConfigRepositoryImpl implements AppConfigRepository {
  final AppConfigRemoteDataSource _remoteSource;
  final AppConfigLocalDataSource _localSource;
  const AppConfigRepositoryImpl(this._remoteSource, this._localSource);

  @override
  Future<AppConfig> getAppConfig() async {
    final cached = await _localSource.readCached();
    if (cached != null) return cached;

    final config = await _remoteSource.getConfigurations();
    await _localSource.save(config);
    return config;
  }
}
