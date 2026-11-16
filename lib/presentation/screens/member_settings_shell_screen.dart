import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/member_settings_provider.dart';
import 'document_lookup_screen.dart';
import 'member_settings_screen.dart';

class MemberSettingsShellScreen extends StatefulWidget {
  const MemberSettingsShellScreen({super.key});

  @override
  State<MemberSettingsShellScreen> createState() =>
      _MemberSettingsShellScreenState();
}

class _MemberSettingsShellScreenState extends State<MemberSettingsShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Mi Perfil'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Mi Perfil'),
          subtitle: context.tr(
            'Ingresa tu número de documento para editar tu perfil, preferencias y familia.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<MemberSettingsProvider>(),
      child: const MemberSettingsScreen(),
    );
  }
}
