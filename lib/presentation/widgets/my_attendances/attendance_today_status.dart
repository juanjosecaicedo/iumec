import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../providers/auto_attendance_provider.dart';

/// What the "Hoy" card says, worked out from automatic attendance.
class AttendanceTodayStatus {
  final IconData icon;
  final String title;
  final String subtitle;

  /// True once today's attendance is registered (shown in green).
  final bool done;

  const AttendanceTodayStatus(this.icon, this.title, this.subtitle, {this.done = false});

  static AttendanceTodayStatus of(BuildContext context, AutoAttendanceProvider auto) {
    final ctx = auto.contextData;
    final enabled = ctx?.enabled ?? false;

    if (auto.status == AutoAttendanceMonitorStatus.checkedIn && auto.autoRegisteredToday.isNotEmpty) {
      return AttendanceTodayStatus(
        Icons.check_circle_outline,
        context.tr('Asistencia registrada hoy'),
        auto.autoRegisteredToday.first.title,
        done: true,
      );
    }
    if (enabled && auto.status == AutoAttendanceMonitorStatus.permissionDenied) {
      return AttendanceTodayStatus(
        Icons.location_off_outlined,
        context.tr('Ubicación desactivada'),
        context.tr('Activa el permiso de ubicación para asistencia automática.'),
      );
    }

    final how = enabled
        ? '${context.tr('Se registrará sola cuando estés a')} ${ctx!.radiusMeters} m ${context.tr('de la sede')}.'
        : context.tr('Regístrala cuando llegues a la sede.');
    final dist = enabled && auto.lastDistanceMeters != null
        ? ' ${context.tr('Ahora estás a')} ${auto.lastDistanceMeters!.round()} m.'
        : '';

    final services = ctx?.pendingServicesToday ?? const [];
    if (services.isNotEmpty) {
      final s = services.first;
      return AttendanceTodayStatus(
        Icons.schedule,
        '${context.tr('Hoy, culto a las')} ${formatServiceTime(s.startTime)}',
        '$how$dist',
      );
    }
    final events = ctx?.pendingEventsToday ?? const [];
    if (events.isNotEmpty) {
      return AttendanceTodayStatus(
        Icons.event_outlined,
        '${context.tr('Hoy')}: ${events.first.title}',
        '$how$dist',
      );
    }
    return AttendanceTodayStatus(
      Icons.event_available_outlined,
      context.tr('Nada pendiente hoy'),
      context.tr('Sin servicios o eventos pendientes por registrar hoy.'),
    );
  }
}
