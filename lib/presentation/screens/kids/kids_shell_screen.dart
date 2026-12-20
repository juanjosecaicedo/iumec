import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kid_pickup_people_provider.dart';
import '../../providers/kids_checkin_provider.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup_screen.dart';
import 'kids_screen.dart';

/// Entry to the kids check-in: asks who the member is, then shows their children.
class KidsShellScreen extends StatefulWidget {
  const KidsShellScreen({super.key});

  @override
  State<KidsShellScreen> createState() => _KidsShellScreenState();
}

class _KidsShellScreenState extends State<KidsShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<MemberSessionProvider>().init());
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
        title: context.tr('Mis niños'),
        subtitle: context.tr('Ingresa tu número de documento para hacer el check-in de tus hijos.'),
      );
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<KidsCheckinProvider>()),
        ChangeNotifierProvider.value(value: sl<KidPickupPeopleProvider>()),
      ],
      child: KidsScreen(memberId: session.profile!.id),
    );
  }
}
