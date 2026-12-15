import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/attendance.dart';
import '../../../domain/entities/church_service.dart';
import 'attendance_calendar_large_cell.dart';

/// One day of the calendar: green when attended, ink when picked, ringed
/// when it is today, with a dot when the church had a service that was not
/// registered (lighter while it is still to come).
class AttendanceCalendarDayCell extends StatelessWidget {
  final int day;
  final List<Attendance> attendances;
  final List<ChurchService> services;
  final bool servicePassed;
  final bool isToday;
  final bool isSelected;
  final bool large;
  final VoidCallback onTap;

  const AttendanceCalendarDayCell({
    super.key,
    required this.day,
    required this.attendances,
    required this.services,
    required this.servicePassed,
    required this.isToday,
    required this.isSelected,
    required this.large,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (large) {
      return AttendanceCalendarLargeCell(
        day: day,
        attendances: attendances,
        services: services,
        servicePassed: servicePassed,
        isToday: isToday,
        isSelected: isSelected,
        onTap: onTap,
      );
    }
    final cs = Theme.of(context).colorScheme;
    final attended = attendances.isNotEmpty;
    final fill = attended ? cs.primary : (isSelected ? cs.onSurface : Colors.transparent);
    final ink = attended ? cs.onPrimary : (isSelected ? cs.surface : cs.onSurface);
    final ring = isSelected && attended
        ? Border.all(color: cs.onSurface, width: 2)
        : (isToday && !isSelected ? Border.all(color: cs.onSurface, width: 1.5) : null);
    final dot = !attended && services.isNotEmpty
        ? (servicePassed ? cs.onSurfaceVariant : cs.outlineVariant)
        : Colors.transparent;
    final label = attended
        ? '$day, ${context.tr('asististe')}'
        : services.isNotEmpty
            ? '$day, ${context.tr('hubo culto')}'
            : '$day';

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 46,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: ring),
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: attended || isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: ink,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(width: 4, height: 4, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          ]),
        ),
      ),
    );
  }
}
