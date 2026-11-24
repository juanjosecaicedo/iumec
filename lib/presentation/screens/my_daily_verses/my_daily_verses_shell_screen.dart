import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_daily_verses_provider.dart';
import '../document_lookup_screen.dart';
import 'my_daily_verses_screen.dart';

/// Asks for the document when needed, then shows the member's publications.
class MyDailyVersesShellScreen extends StatefulWidget {
  const MyDailyVersesShellScreen({super.key});

  @override
  State<MyDailyVersesShellScreen> createState() => _MyDailyVersesShellScreenState();
}

class _MyDailyVersesShellScreenState extends State<MyDailyVersesShellScreen> {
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
    final title = context.tr('Mis publicaciones');
    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final profile = session.profile;
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: DocumentLookupScreen(
          session: session,
          title: title,
          subtitle: context.tr('Ingresa tu número de documento para ver tus versículos publicados.'),
        ),
      );
    }
    return ChangeNotifierProvider(
      key: ValueKey(profile.id),
      create: (_) => sl<MyDailyVersesProvider>()
        ..load(memberId: profile.id, documentNumber: profile.documentNumber),
      child: const MyDailyVersesScreen(),
    );
  }
}
