import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/appointment_detail_provider.dart';

Future<void> rescheduleAppointmentWithPicker(
  BuildContext context, {
  required Appointment appointment,
  required int memberId,
  void Function(Appointment updated)? onRescheduled,
}) async {
  final now = DateTime.now();
  final initial = appointment.scheduledAt.isAfter(now)
      ? appointment.scheduledAt
      : now.add(const Duration(days: 1));
  final date = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: now,
    lastDate: now.add(const Duration(days: 90)),
  );
  if (date == null || !context.mounted) return;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (time == null || !context.mounted) return;

  final nextDt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
  final p = context.read<AppointmentDetailProvider>();
  final ok = await p.reschedule(
    id: appointment.id,
    memberId: memberId,
    scheduledAt: nextDt,
  );
  if (!context.mounted) return;
  if (ok && p.appointment != null) {
    onRescheduled?.call(p.appointment!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Cita reprogramada con éxito'))),
    );
  } else if (p.error != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.error!)));
  }
}
