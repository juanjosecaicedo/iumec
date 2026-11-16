import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/small_groups_provider.dart';
import 'document_lookup_screen.dart';
import 'small_groups_screen.dart';

class SmallGroupsShellScreen extends StatefulWidget {
  const SmallGroupsShellScreen({super.key});

  @override
  State<SmallGroupsShellScreen> createState() => _SmallGroupsShellScreenState();
}

class _SmallGroupsShellScreenState extends State<SmallGroupsShellScreen> {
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
        appBar: AppBar(title: Text(context.tr('Células'))),
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Células'),
          subtitle: context.tr(
            'Ingresa tu número de documento para explorar y unirte a una célula.',
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: sl<SmallGroupsProvider>(),
      child: const SmallGroupsScreen(),
    );
  }
}
