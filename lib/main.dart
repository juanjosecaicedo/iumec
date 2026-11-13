import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations, GlobalCupertinoLocalizations;
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/di/injection.dart';
import 'core/services/push_notification_service.dart';
import 'design_system.dart';
import 'firebase_options.dart';
import 'presentation/providers/app_config_provider.dart';
import 'presentation/providers/app_settings_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/daily_verse_provider.dart';
import 'presentation/providers/member_session_provider.dart';
import 'presentation/providers/volunteering_config_provider.dart';
import 'presentation/widgets/app_upgrade_alert.dart';
import 'presentation/widgets/navigation_shell.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  await initializeDateFormatting('es_CO', null);
  await initializeDateFormatting('en', null);
  setupDependencies();
  sl<PushNotificationService>().init();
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
            supportedLocales: const [Locale('es'), Locale('en')],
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
