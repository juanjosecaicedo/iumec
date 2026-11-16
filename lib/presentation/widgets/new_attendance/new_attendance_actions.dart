import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../../providers/pending_attendance_provider.dart';

Future<void> registerPendingEvent(
  BuildContext context, {
  required int memberId,
  required PendingEvent event,
  VoidCallback? onCreated,
}) async {
  final provider = context.read<PendingAttendanceProvider>();
  final success = await provider.register(
    memberId: memberId,
    eventId: event.id,
  );
  if (!context.mounted) return;
  _handleRegisterResult(
    context,
    success: success,
    label: event.title,
    error: provider.registerError,
    onCreated: onCreated,
  );
}

Future<void> registerPendingService(
  BuildContext context, {
  required int memberId,
  required PendingService service,
  VoidCallback? onCreated,
}) async {
  final now = DateTime.now();
  final daysSinceServiceDay = (now.weekday - service.day) % 7;
  final initialDate = now.subtract(Duration(days: daysSinceServiceDay));
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: now.subtract(const Duration(days: 30)),
    lastDate: now,
    locale: const Locale('es', 'CO'),
    selectableDayPredicate: (date) => date.weekday == service.day,
  );
  if (picked == null || !context.mounted) return;

  final provider = context.read<PendingAttendanceProvider>();
  final success = await provider.register(
    memberId: memberId,
    serviceId: service.id,
    date: picked,
  );
  if (!context.mounted) return;
  _handleRegisterResult(
    context,
    success: success,
    label: service.name,
    error: provider.registerError,
    onCreated: onCreated,
  );
}

void _handleRegisterResult(
  BuildContext context, {
  required bool success,
  required String label,
  String? error,
  VoidCallback? onCreated,
}) {
  if (success) {
    onCreated?.call();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${context.tr('Asistencia registrada')}: "$label".'),
      ),
    );
  } else if (error != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: LuminaFaithDesignSystem.error,
      ),
    );
  }
}
