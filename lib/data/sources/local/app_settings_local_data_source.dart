import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/app_settings.dart';

@lazySingleton
class AppSettingsLocalDataSource {
  const AppSettingsLocalDataSource();

  static const _themeModeKey = 'app_theme_mode';
  static const _languageCodeKey = 'app_language_code';

  Future<AppSettings> readSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTheme = prefs.getString(_themeModeKey);
    final languageCode = prefs.getString(_languageCodeKey);

    final themeMode = switch (rawTheme) {
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      _ => AppThemeMode.system,
    };

    return AppSettings(themeMode: themeMode, languageCode: languageCode);
  }

  Future<void> saveThemeMode(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> saveLanguageCode(String? languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    if (languageCode == null || languageCode.isEmpty) {
      await prefs.remove(_languageCodeKey);
    } else {
      await prefs.setString(_languageCodeKey, languageCode);
    }
  }
}
