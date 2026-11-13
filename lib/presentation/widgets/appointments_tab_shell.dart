import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/member_session_provider.dart';
import '../screens/document_lookup_screen.dart';
import '../screens/my_appointments_screen.dart';

import '../../core/l10n/app_strings.dart';
class AppointmentsTabShell extends StatefulWidget {
  const AppointmentsTabShell({super.key});

  @override
  State<AppointmentsTabShell> createState() => _AppointmentsTabShellState();
}

class _AppointmentsTabShellState extends State<AppointmentsTabShell> {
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
        title: context.tr('Mis Citas'),
        subtitle: context.tr(
          'Ingresa tu número de documento para ver o gestionar tus citas.',
        ),
      );
    }

    return const MyAppointmentsScreen();
  }
}
