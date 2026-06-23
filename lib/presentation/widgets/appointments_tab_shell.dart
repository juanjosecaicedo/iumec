import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_session_provider.dart';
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
      context.read<AppointmentSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppointmentSessionProvider>();

    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!session.isIdentified) {
      return const DocumentLookupScreen();
    }

    return const MyAppointmentsScreen();
  }
}
