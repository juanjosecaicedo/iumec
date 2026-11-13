import 'package:material_ui/material_ui.dart';
import 'translations_en.dart';

class AppStrings {
  final String code;

  const AppStrings(this.code);

  factory AppStrings.of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return AppStrings(locale?.languageCode ?? 'es');
  }

  static String tr(BuildContext context, String text) {
    final strings = AppStrings.of(context);
    return strings.t(text);
  }

  String t(String text) {
    if (!isEnglish) return text;
    return enTranslations[text] ?? text;
  }

  bool get isEnglish => code == 'en';

  String get settingsTitle => isEnglish ? 'Settings' : 'Configuración';
  String get appearanceSection => isEnglish ? 'Appearance' : 'Apariencia';
  String get themeTitle => isEnglish ? 'App Theme' : 'Tema de la aplicación';
  String get themeSystem => isEnglish ? 'System default' : 'Del sistema';
  String get themeSystemDesc => isEnglish
      ? 'Follow your device brightness setting'
      : 'Sigue el modo claro u oscuro de tu dispositivo';
  String get themeLight => isEnglish ? 'Light' : 'Blanco (Claro)';
  String get themeLightDesc =>
      isEnglish ? 'Always use light appearance' : 'Usar siempre fondo claro';
  String get themeDark => isEnglish ? 'Dark' : 'Oscuro';
  String get themeDarkDesc =>
      isEnglish ? 'Always use dark appearance' : 'Usar siempre fondo oscuro';

  String get languageSection => isEnglish ? 'Language' : 'Idioma';
  String get languageTitle => isEnglish ? 'App Language' : 'Idioma de la app';
  String get languageApiDefault =>
      isEnglish ? 'Server default' : 'Predeterminado (API)';
  String languageApiDefaultDesc(String apiLangName) => isEnglish
      ? 'Configured from server ($apiLangName)'
      : 'Configurado desde la API ($apiLangName)';
  String get spanish => 'Español';
  String get english => 'English';
  String get signIn => isEnglish ? 'Sign in' : 'Identificarme';
}

extension AppStringsContext on BuildContext {
  String tr(String text) => AppStrings.tr(this, text);
}
