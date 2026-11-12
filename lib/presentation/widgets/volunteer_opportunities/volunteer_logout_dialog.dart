import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';
import '../../providers/volunteer_opportunities_provider.dart';

Future<void> confirmVolunteerLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Cambiar identificación'),
      content: const Text('¿Deseas salir y buscar otro número de documento?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Salir'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    context.read<VolunteerOpportunitiesProvider>().reset();
    context.read<MyVolunteerEnrollmentsProvider>().reset();
    context.read<MemberSessionProvider>().clearSession();
  }
}
