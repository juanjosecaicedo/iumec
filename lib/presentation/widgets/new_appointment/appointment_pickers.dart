import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/new_appointment_provider.dart';
import 'appointment_actions.dart';
import 'appointment_time_slot_sheet.dart';

Future<DateTime?> pickAppointmentDate(BuildContext context) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: now.add(const Duration(days: 1)),
    firstDate: now,
    lastDate: now.add(const Duration(days: 90)),
    locale: const Locale('es', 'CO'),
  );
  if (picked == null || !context.mounted) return null;
  final d =
      '${picked.year.toString().padLeft(4, '0')}-'
      '${picked.month.toString().padLeft(2, '0')}-'
      '${picked.day.toString().padLeft(2, '0')}';
  context.read<NewAppointmentProvider>().loadSlots(d);
  return picked;
}

Future<TimeOfDay?> pickAppointmentTime(
  BuildContext context, {
  required DateTime? selectedDate,
}) async {
  if (selectedDate == null) {
    showAppointmentError(context, 'Primero selecciona una fecha.');
    return null;
  }
  final slots = context.read<NewAppointmentProvider>().slots;
  return showAppointmentTimeSlotSheet(
    context,
    selectedDate: selectedDate,
    slotsResult: slots,
  );
}
