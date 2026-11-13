import 'package:injectable/injectable.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/app_settings_repository.dart';
import '../sources/local/app_settings_local_data_source.dart';

@LazySingleton(as: AppSettingsRepository)
class AppSettingsRepositoryImpl implements AppSettingsRepository {
  final AppSettingsLocalDataSource _localSource;
  const AppSettingsRepositoryImpl(this._localSource);

  @override
  Future<AppSettings> getSettings() => _localSource.readSettings();

  @override
  Future<void> saveThemeMode(AppThemeMode mode) =>
      _localSource.saveThemeMode(mode);

  @override
  Future<void> saveLanguageCode(String? languageCode) =>
      _localSource.saveLanguageCode(languageCode);
}
