import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'core/l10n/app_localization_delegates.dart';
import 'package:provider/provider.dart';
import 'package:video_player_media_kit/video_player_media_kit.dart';
import 'core/di/injection.dart';
import 'core/services/in_app_update_service.dart';
import 'core/services/daily_content_refresh_service.dart';
import 'core/services/notification_navigation_service.dart';
import 'core/services/push_notification_service.dart';
import 'design_system.dart';
import 'firebase_options.dart';
import 'core/services/onboarding_prefs.dart';
import 'core/theme/app_fonts.dart';
import 'presentation/widgets/onboarding/app_start_gate.dart';
import 'presentation/providers/daily_verse_assignment_provider.dart';
import 'presentation/providers/app_config_provider.dart';
import 'presentation/providers/app_settings_provider.dart';
import 'presentation/providers/member_online_presence.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/auto_attendance_provider.dart';
import 'presentation/providers/daily_verse_provider.dart';
import 'presentation/providers/member_session_provider.dart';
import 'presentation/providers/volunteering_config_provider.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> _initFirebaseIfSupported() async {
  final isSupported = kIsWeb || defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows;
  if (!isSupported) return;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    }
  } catch (e) {
    debugPrint('[Firebase] initializeApp skipped or failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    VideoPlayerMediaKit.ensureInitialized(
      android: true, iOS: true, linux: true, windows: true, macOS: true,
    );
  }
  // Meanwhile, the rest starts up.
  final fonts = AppFonts.load();
  await _initFirebaseIfSupported();
  await initializeDateFormatting('es_CO', null);
  await initializeDateFormatting('en', null);
  setupDependencies();
  final onboardingDone = await OnboardingPrefs.isDone();
  // Until the onboarding asks (or if notifications were left off there), the
  // app doesn't show the notification prompt at start-up.
  sl<PushNotificationService>().deferPermission =
      !onboardingDone || await OnboardingPrefs.notificationsOff();
  sl<PushNotificationService>().init();
  sl<NotificationNavigationService>().init();
  sl<DailyContentRefreshService>().init();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    sl<InAppUpdateService>().start();
  });
  await fonts;
  runApp(IumecApp(showOnboarding: !onboardingDone));
}

class IumecApp extends StatelessWidget {
  final bool showOnboarding;
  const IumecApp({super.key, this.showOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<AuthProvider>()..restoreSession()),
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()..init()),
        ChangeNotifierProvider.value(value: sl<AppConfigProvider>()..load()),
        ChangeNotifierProvider.value(value: sl<AppSettingsProvider>()..init()),
        ChangeNotifierProvider.value(value: sl<VolunteeringConfigProvider>()..ensureLoaded()),
        ChangeNotifierProvider.value(value: sl<DailyVerseProvider>()),
        ChangeNotifierProvider.value(value: sl<DailyVerseAssignmentProvider>()),
        ProxyProvider<MemberSessionProvider, MemberOnlinePresence>(
          lazy: false,
          create: (_) => sl<MemberOnlinePresence>(),
          update: (_, session, presence) =>
              (presence ?? sl<MemberOnlinePresence>())..sync(session.profile?.id),
          dispose: (_, presence) => presence.dispose(),
        ),
        ChangeNotifierProxyProvider<MemberSessionProvider, AutoAttendanceProvider>(
          create: (_) => sl<AutoAttendanceProvider>(),
          update: (_, session, auto) => (auto ?? sl<AutoAttendanceProvider>())
            ..syncMemberSession(session.profile?.id, churchId: session.profile?.churchId),
        ),
      ],
      child: Consumer2<AppSettingsProvider, AppConfigProvider>(
        builder: (context, settings, appConfig, _) => MaterialApp(
          navigatorKey: sl<NotificationNavigationService>().navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'IUMEC',
          theme: LuminaFaithDesignSystem.themeData,
          darkTheme: LuminaFaithDesignSystem.darkThemeData,
          themeMode: settings.flutterThemeMode,
          home: AppStartGate(showOnboarding: showOnboarding),
          supportedLocales: const [Locale('es'), Locale('en')],
          localizationsDelegates: appLocalizationDelegates,
          locale: settings.resolveLocale(appConfig.config?.systemLanguage),
        ),
      ),
    );
  }
}
