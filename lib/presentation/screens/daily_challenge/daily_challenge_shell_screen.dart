import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup_screen.dart';
import 'daily_challenge_hub_screen.dart';
import 'daily_challenge_routes.dart';

/// Entry point from the menu: asks the member to identify, then opens the hub.
class DailyChallengeShellScreen extends StatefulWidget {
  const DailyChallengeShellScreen({super.key});

  @override
  State<DailyChallengeShellScreen> createState() =>
      _DailyChallengeShellScreenState();
}

class _DailyChallengeShellScreenState extends State<DailyChallengeShellScreen> {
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
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Reto diario'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Reto diario'),
          subtitle: context.tr(
            'Ingresa tu número de documento para responder el reto diario y sumar puntos.',
          ),
        ),
      );
    }
    return withDailyChallengeProviders(const DailyChallengeHubScreen());
  }
}
