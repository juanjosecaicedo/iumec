import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/attendance_month.dart';
import '../../providers/attendance_calendar_provider.dart';

/// Switches the history between the month calendar and the list.
class AttendanceViewToggle extends StatelessWidget {
  const AttendanceViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<AttendanceCalendarProvider>();
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<AttendanceView>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: AttendanceView.calendar,
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: Text(context.tr('Calendario')),
          ),
          ButtonSegment(
            value: AttendanceView.list,
            icon: const Icon(Icons.view_list_outlined, size: 18),
            label: Text(context.tr('Lista')),
          ),
        ],
        selected: {calendar.view},
        onSelectionChanged: (s) => calendar.setView(s.first),
      ),
    );
  }
}
