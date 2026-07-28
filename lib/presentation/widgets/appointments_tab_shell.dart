import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_session_provider.dart';
import '../screens/document_lookup_screen.dart';
import '../screens/my_appointments_screen.dart';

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
        title: 'Mis Citas',
        subtitle:
            'Ingresa tu número de documento para ver o gestionar '
            'tus citas.',
      );
    }

    return const MyAppointmentsScreen();
  }
}
