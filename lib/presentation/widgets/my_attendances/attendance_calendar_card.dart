import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/attendance_calendar_provider.dart';
import '../../providers/my_attendances_provider.dart';
import 'attendance_calendar_grid.dart';
import 'attendance_calendar_legend.dart';

/// The month calendar: title, how many services were attended, the days and
/// the legend. [large] shows each day's service names (wide layouts).
class AttendanceCalendarCard extends StatelessWidget {
  final bool large;
  const AttendanceCalendarCard({super.key, this.large = false});

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<AttendanceCalendarProvider>();
    final list = context.watch<MyAttendancesProvider>();
    final month = calendar.monthOf(list.items);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final raw = DateFormat('MMMM y', lang).format(month.month);
    final title = raw.isEmpty ? raw : raw[0].toUpperCase() + raw.substring(1);
    final count = month.byDay.values.fold<int>(0, (n, l) => n + l.length);
    final held = month.servicesHeld;
    final progress = held > 0
        ? '${month.servicesAttended} ${context.tr('de')} $held ${context.tr('cultos asistidos')}'
        : '$count ${context.tr('asistencias')}';
    final busy = list.loading || list.loadingMore;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconButton(
            tooltip: context.tr('Mes anterior'),
            onPressed: calendar.previousMonth,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(progress, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (!calendar.isCurrentMonth)
            TextButton(onPressed: calendar.goToToday, child: Text(context.tr('Hoy'))),
          IconButton(
            tooltip: context.tr('Mes siguiente'),
            onPressed: calendar.nextMonth,
            icon: const Icon(Icons.chevron_right),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: busy ? null : (held > 0 ? (month.servicesAttended / held).clamp(0.0, 1.0) : 0),
              backgroundColor: cs.surfaceContainer,
            ),
          ),
        ),
        AttendanceCalendarGrid(month: month, selected: calendar.selected, onSelect: calendar.select, large: large),
        const SizedBox(height: 12),
        const AttendanceCalendarLegend(),
      ]),
    );
  }
}
