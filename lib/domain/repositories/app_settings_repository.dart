import '../entities/app_settings.dart';

abstract class AppSettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveThemeMode(AppThemeMode mode);
  Future<void> saveLanguageCode(String? languageCode);
}
