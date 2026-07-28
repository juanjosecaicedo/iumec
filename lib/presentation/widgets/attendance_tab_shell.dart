import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_session_provider.dart';
import '../screens/document_lookup_screen.dart';
import '../screens/my_attendances_screen.dart';

class AttendanceTabShell extends StatefulWidget {
  const AttendanceTabShell({super.key});

  @override
  State<AttendanceTabShell> createState() => _AttendanceTabShellState();
}

class _AttendanceTabShellState extends State<AttendanceTabShell> {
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
        title: 'Asistencia',
        subtitle:
            'Ingresa tu número de documento para registrar tu asistencia '
            'a eventos o servicios.',
      );
    }

    return const MyAttendancesScreen();
  }
}
