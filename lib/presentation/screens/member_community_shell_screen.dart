import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_community_provider.dart';
import '../providers/member_session_provider.dart';
import 'document_lookup_screen.dart';
import 'member_community_screen.dart';

class MemberCommunityShellScreen extends StatefulWidget {
  const MemberCommunityShellScreen({super.key});

  @override
  State<MemberCommunityShellScreen> createState() =>
      _MemberCommunityShellScreenState();
}

class _MemberCommunityShellScreenState
    extends State<MemberCommunityShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Mi Comunidad'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Mi Comunidad'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver tu perfil espiritual y cumpleaños.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<MemberCommunityProvider>(),
      child: const MemberCommunityScreen(),
    );
  }
}
