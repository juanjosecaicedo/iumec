import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/attendance.dart';
import '../../../domain/entities/church_service.dart';
import '../../providers/attendance_calendar_provider.dart';
import '../../providers/my_attendances_provider.dart';
import '../churches/service_audience_chip.dart';
import '../member_list/member_list_navigation.dart';
import 'attendance_day_row.dart';

/// What happened on the day picked in the calendar: its attendances (each
/// opens its detail), or whether the church had a service that day.
class AttendanceDayPanel extends StatelessWidget {
  final int memberId;
  const AttendanceDayPanel({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<AttendanceCalendarProvider>();
    final month = calendar.monthOf(context.watch<MyAttendancesProvider>().items);
    final cs = Theme.of(context).colorScheme;
    final date = calendar.selected;
    final inMonth = date.year == month.month.year && date.month == month.month.month;
    final attendances = inMonth ? month.byDay[date.day] ?? const <Attendance>[] : const <Attendance>[];
    final services = inMonth ? month.servicesByDay[date.day] ?? const <ChurchService>[] : const <ChurchService>[];
    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(date, now);
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final raw = DateFormat.MMMMEEEEd(lang).format(date);
    final title = '${isToday ? '${context.tr('Hoy')} · ' : ''}${raw[0].toUpperCase()}${raw.substring(1)}';

    final rows = <Widget>[];
    if (attendances.isNotEmpty) {
      for (final a in attendances) {
        rows.add(AttendanceDayRow(
          icon: Icons.check,
          done: true,
          title: a.title,
          subtitle: a.type == AttendanceTargetType.service ? context.tr('Servicio') : context.tr('Evento'),
          onTap: () => openAttendanceDetailScreen(context, attendanceId: a.id, memberId: memberId),
        ));
      }
    } else if (services.isNotEmpty) {
      for (final s in services) {
        final time = formatServiceTime(s.startTime);
        final passed = month.serviceStart(date.day, s).isBefore(now);
        final audience = s.isSegmentedAudience
            ? ' · ${ServiceAudienceChip.labelFor(context, s.targetAudience)}'
            : '';
        rows.add(AttendanceDayRow(
          icon: passed ? Icons.remove : Icons.schedule,
          title: '${s.name} · $time',
          subtitle: '${passed ? context.tr('No hay asistencia registrada') : isToday ? context.tr('Regístrala al llegar a la sede') : context.tr('Próximo culto')}$audience',
        ));
      }
    } else {
      rows.add(AttendanceDayRow(
        icon: Icons.remove,
        title: context.tr('Sin cultos este día'),
        subtitle: context.tr('Tu sede no tiene servicios programados'),
      ));
    }

    return Semantics(
      liveRegion: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 8), child: r),
      ]),
    );
  }
}
