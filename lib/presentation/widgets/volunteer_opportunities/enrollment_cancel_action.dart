import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';

Future<void> cancelVolunteerEnrollment(
  BuildContext context, {
  required VolunteerEnrollment enrollment,
  required int memberId,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Cancelar vinculación'),
      content: const Text(
        '¿Estás seguro de que deseas cancelar esta vinculación? Esta '
        'acción no se puede deshacer.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('No, mantener'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: LuminaFaithDesignSystem.error,
          ),
          child: const Text('Sí, cancelar'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final provider = context.read<MyVolunteerEnrollmentsProvider>();
  final success = await provider.cancel(id: enrollment.id, memberId: memberId);
  if (!context.mounted) return;
  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vinculación cancelada exitosamente.')),
    );
  } else if (provider.error != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error!),
        backgroundColor: LuminaFaithDesignSystem.error,
      ),
    );
  }
}
