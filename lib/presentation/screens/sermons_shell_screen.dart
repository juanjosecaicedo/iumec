import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/sermons_provider.dart';
import 'document_lookup_screen.dart';
import 'sermons_screen.dart';

class SermonsShellScreen extends StatefulWidget {
  const SermonsShellScreen({super.key});

  @override
  State<SermonsShellScreen> createState() => _SermonsShellScreenState();
}

class _SermonsShellScreenState extends State<SermonsShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Prédicas'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Prédicas'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver las prédicas y series de tu iglesia.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<SermonsProvider>(),
      child: const SermonsScreen(),
    );
  }
}
