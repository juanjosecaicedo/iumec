import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations, GlobalCupertinoLocalizations;
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/di/injection.dart';
import 'design_system.dart';
import 'presentation/providers/app_config_provider.dart';
import 'presentation/providers/app_settings_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/daily_verse_provider.dart';
import 'presentation/providers/member_session_provider.dart';
import 'presentation/providers/volunteering_config_provider.dart';
import 'presentation/widgets/app_upgrade_alert.dart';
import 'presentation/widgets/navigation_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO', null);
  await initializeDateFormatting('en', null);
  setupDependencies();
  runApp(const IumecApp());
}

class IumecApp extends StatelessWidget {
  const IumecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: sl<AuthProvider>()..restoreSession(),
        ),
        ChangeNotifierProvider.value(
          value: sl<MemberSessionProvider>()..init(),
        ),
        ChangeNotifierProvider.value(value: sl<AppConfigProvider>()..load()),
        ChangeNotifierProvider.value(value: sl<AppSettingsProvider>()..init()),
        ChangeNotifierProvider.value(
          value: sl<VolunteeringConfigProvider>()..ensureLoaded(),
        ),
        ChangeNotifierProvider.value(value: sl<DailyVerseProvider>()),
      ],
      child: Consumer2<AppSettingsProvider, AppConfigProvider>(
        builder: (context, settings, appConfig, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'IUMEC',
            theme: LuminaFaithDesignSystem.themeData,
            darkTheme: LuminaFaithDesignSystem.darkThemeData,
            themeMode: settings.flutterThemeMode,
            home: AppUpgradeAlert(child: const NavigationShell()),
            supportedLocales: const [
              Locale('es', 'CO'),
              Locale('es'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: settings.resolveLocale(appConfig.config?.systemLanguage),
          );
        },
      ),
    );
  }
}
