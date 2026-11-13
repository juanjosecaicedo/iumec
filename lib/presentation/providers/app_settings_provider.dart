import 'package:material_ui/material_ui.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/get_app_settings_usecase.dart';
import '../../domain/usecases/save_language_code_usecase.dart';
import '../../domain/usecases/save_theme_mode_usecase.dart';

@lazySingleton
class AppSettingsProvider extends ChangeNotifier {
  final GetAppSettingsUseCase _getSettings;
  final SaveThemeModeUseCase _saveThemeMode;
  final SaveLanguageCodeUseCase _saveLanguageCode;

  AppSettingsProvider(
    this._getSettings,
    this._saveThemeMode,
    this._saveLanguageCode,
  );

  AppThemeMode _themeMode = AppThemeMode.system;
  String? _languageCode;
  bool _initialized = false;

  AppThemeMode get themeMode => _themeMode;
  String? get selectedLanguageCode => _languageCode;
  bool get initialized => _initialized;

  ThemeMode get flutterThemeMode => switch (_themeMode) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    AppThemeMode.system => ThemeMode.system,
  };

  Locale resolveLocale(String? apiLanguageCode) {
    final code = _normalizeCode(_languageCode ?? apiLanguageCode);
    return code == 'en' ? const Locale('en') : const Locale('es', 'CO');
  }

  String resolveLanguageCode(String? apiLanguageCode) =>
      _normalizeCode(_languageCode ?? apiLanguageCode);

  String _normalizeCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'es';
    final lower = raw.trim().toLowerCase();
    if (lower.startsWith('en')) return 'en';
    return 'es';
  }

  Future<void> init() async {
    final settings = await _getSettings();
    _themeMode = settings.themeMode;
    _languageCode = settings.languageCode;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _saveThemeMode(mode);
  }

  Future<void> setLanguageCode(String? languageCode) async {
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    notifyListeners();
    await _saveLanguageCode(languageCode);
  }
}
