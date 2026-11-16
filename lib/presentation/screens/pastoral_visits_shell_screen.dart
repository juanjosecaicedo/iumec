import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/pastoral_visits_provider.dart';
import 'document_lookup_screen.dart';
import 'pastoral_visits_screen.dart';

class PastoralVisitsShellScreen extends StatefulWidget {
  const PastoralVisitsShellScreen({super.key});

  @override
  State<PastoralVisitsShellScreen> createState() =>
      _PastoralVisitsShellScreenState();
}

class _PastoralVisitsShellScreenState extends State<PastoralVisitsShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Visitas Pastorales'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Visitas Pastorales'),
          subtitle: context.tr(
            'Ingresa tu número de documento para solicitar o ver tus visitas pastorales.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<PastoralVisitsProvider>(),
      child: const PastoralVisitsScreen(),
    );
  }
}
