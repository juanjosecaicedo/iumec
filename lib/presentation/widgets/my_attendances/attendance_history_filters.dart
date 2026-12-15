import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/attendance_month.dart';
import '../../providers/attendance_calendar_provider.dart';
import '../../providers/my_attendances_provider.dart';

/// All / services / events, with the member's totals.
class AttendanceHistoryFilters extends StatelessWidget {
  const AttendanceHistoryFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<AttendanceCalendarProvider>();
    final s = context.watch<MyAttendancesProvider>().summary;
    String label(String text, int? n) => n == null ? context.tr(text) : '${context.tr(text)} · $n';
    final labels = {
      AttendanceFilter.all: label('Todo', s?.totalAttendances),
      AttendanceFilter.services: label('Cultos', s?.totalServices),
      AttendanceFilter.events: label('Eventos', s?.totalEvents),
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final f in AttendanceFilter.values)
          ChoiceChip(
            label: Text(labels[f]!),
            selected: calendar.filter == f,
            onSelected: (_) => calendar.setFilter(f),
          ),
      ],
    );
  }
}
