enum AppThemeMode { system, light, dark }

class AppSettings {
  final AppThemeMode themeMode;
  final String? languageCode;

  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.languageCode,
  });

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? Function()? languageCode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode != null ? languageCode() : this.languageCode,
    );
  }
}
