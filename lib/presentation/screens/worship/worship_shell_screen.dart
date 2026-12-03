import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/worship_access_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../document_lookup_screen.dart';
import 'worship_home_screen.dart';

/// Entry from the side menu: asks the member to sign in first, then opens the ministry.
class WorshipShellScreen extends StatefulWidget {
  const WorshipShellScreen({super.key});

  @override
  State<WorshipShellScreen> createState() => _WorshipShellScreenState();
}

class _WorshipShellScreenState extends State<WorshipShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    if (!session.initialized) {
      return const WorshipScaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!session.isIdentified) {
      return WorshipScaffold(
        maxWidth: WorshipWidths.form,
        appBar: AppBar(title: Text(context.tr('Alabanza'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Alabanza'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver tu agenda de alabanza.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<WorshipAccessProvider>(),
      child: const WorshipHomeScreen(),
    );
  }
}
