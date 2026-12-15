import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../../../domain/entities/church_service.dart';

/// A day of the big calendar on wide layouts: the number and, below, what was
/// attended, "Sin registro" for a missed service, or the time of one to come.
class AttendanceCalendarLargeCell extends StatelessWidget {
  final int day;
  final List<Attendance> attendances;
  final List<ChurchService> services;
  final bool servicePassed;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  const AttendanceCalendarLargeCell({
    super.key,
    required this.day,
    required this.attendances,
    required this.services,
    required this.servicePassed,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final attended = attendances.isNotEmpty;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusMd);
    final border = isSelected || isToday
        ? Border.all(color: cs.onSurface, width: isSelected ? 2 : 1.5)
        : Border.all(color: attended ? cs.primary : cs.outlineVariant);
    final String? note = attended
        ? attendances.map((a) => a.title).join(' · ')
        : services.isEmpty
            ? null
            : servicePassed
                ? context.tr('Sin registro')
                : formatServiceTime(services.first.startTime);

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 84,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: attended ? cs.primaryContainer : cs.surface,
            borderRadius: radius,
            border: border,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '$day',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: attended ? cs.primary : cs.onSurface),
            ),
            const SizedBox(height: 4),
            if (note != null)
              Text(
                attended ? '✓ $note' : note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.25,
                  fontWeight: attended ? FontWeight.w600 : FontWeight.w400,
                  color: attended ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
