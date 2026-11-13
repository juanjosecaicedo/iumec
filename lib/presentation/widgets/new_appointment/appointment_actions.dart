import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../../domain/entities/create_appointment_params.dart';
import '../../providers/new_appointment_provider.dart';

import '../../../core/l10n/app_strings.dart';
Future<void> submitNewAppointment(
  BuildContext context, {
  required int memberId,
  required AppointmentCategory? category,
  required AppointmentType type,
  required DateTime? date,
  required TimeOfDay? time,
  required String location,
  required String notes,
  VoidCallback? onCreated,
}) async {
  if (category == null) return _showError(context, 'Selecciona una categoría.');
  if (date == null || time == null) {
    return _showError(context, 'Selecciona fecha y hora.');
  }
  final loc = location.trim();
  if (type == AppointmentType.inPerson && loc.isEmpty) {
    return _showError(context, 'Ingresa la ubicación para la cita presencial.');
  }
  final trimmedNotes = notes.trim();
  if (trimmedNotes.isEmpty) {
    return _showError(context, 'Ingresa una nota para la cita.');
  }

  final scheduledAt = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  final success = await context.read<NewAppointmentProvider>().submit(
    CreateAppointmentParams(
      memberId: memberId,
      appointmentCategoryId: category.id,
      type: type.apiValue,
      scheduledAt: scheduledAt,
      notes: trimmedNotes,
      location: type == AppointmentType.inPerson ? loc : null,
      meetingLink: null,
    ),
  );
  if (!context.mounted) return;
  if (success) {
    onCreated?.call();
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('Cita creada exitosamente.'))));
  }
}

void showAppointmentError(BuildContext context, String msg) =>
    _showError(context, msg);

void _showError(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: LuminaFaithDesignSystem.error,
    ),
  );
}
