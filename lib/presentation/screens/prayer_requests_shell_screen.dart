import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/prayer_requests_provider.dart';
import '../providers/prayer_wall_provider.dart';
import 'document_lookup_screen.dart';
import 'prayer_requests_screen.dart';

class PrayerRequestsShellScreen extends StatefulWidget {
  const PrayerRequestsShellScreen({super.key});

  @override
  State<PrayerRequestsShellScreen> createState() =>
      _PrayerRequestsShellScreenState();
}

class _PrayerRequestsShellScreenState extends State<PrayerRequestsShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();

    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!session.isIdentified) {
      return DocumentLookupScreen(
        session: session,
        title: context.tr('Muro de Oración'),
        subtitle: context.tr(
          'Ingresa tu número de documento para ver y compartir peticiones de oración.',
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<PrayerRequestsProvider>()),
        ChangeNotifierProvider.value(value: sl<PrayerWallProvider>()),
      ],
      child: const PrayerRequestsScreen(),
    );
  }
}
