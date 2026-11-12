import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/appointment_detail_provider.dart';

Future<bool?> showCancelAppointmentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Cancelar cita'),
      content: const Text(
        '¿Estás seguro de que deseas cancelar esta cita? Esta acción no se puede deshacer.',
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
}

Future<void> cancelAppointmentWithConfirmation(
  BuildContext context, {
  required int id,
  required int memberId,
  void Function(Appointment updated)? onCancelled,
}) async {
  final confirmed = await showCancelAppointmentDialog(context);
  if (confirmed != true || !context.mounted) return;

  final provider = context.read<AppointmentDetailProvider>();
  final success = await provider.cancel(id: id, memberId: memberId);

  if (!context.mounted) return;
  if (success && provider.appointment != null) {
    onCancelled?.call(provider.appointment!);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cita cancelada exitosamente.')),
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
