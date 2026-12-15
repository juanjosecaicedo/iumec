import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/attendance_month.dart';
import 'attendance_calendar_day_cell.dart';

/// Weekday initials and the month's days, weeks starting on Monday.
class AttendanceCalendarGrid extends StatelessWidget {
  final AttendanceMonth month;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final bool large;

  const AttendanceCalendarGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.onSelect,
    this.large = false,
  });

  static const _weekdays = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final total = ((month.leadingBlanks + month.daysInMonth + 6) ~/ 7) * 7;

    Widget cell(int index) {
      final day = index - month.leadingBlanks + 1;
      if (day < 1 || day > month.daysInMonth) return const SizedBox.shrink();
      final date = month.dateOf(day);
      final services = month.servicesByDay[day] ?? const [];
      return AttendanceCalendarDayCell(
        day: day,
        attendances: month.byDay[day] ?? const [],
        services: services,
        servicePassed: services.any((s) => month.serviceStart(day, s).isBefore(now)),
        isToday: date == today,
        isSelected: date == selected,
        large: large,
        onTap: () => onSelect(date),
      );
    }

    return Column(children: [
      Row(children: [
        for (final d in _weekdays)
          Expanded(
            child: Text(
              large ? context.tr(d).substring(0, 3) : context.tr(d).substring(0, 1),
              textAlign: large ? TextAlign.start : TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
            ),
          ),
      ]),
      const SizedBox(height: 6),
      for (var row = 0; row < total ~/ 7; row++)
        Padding(
          padding: EdgeInsets.only(bottom: large ? 6 : 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var col = 0; col < 7; col++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: large ? 3 : 0),
                  child: cell(row * 7 + col),
                ),
              ),
          ]),
        ),
    ]);
  }
}
