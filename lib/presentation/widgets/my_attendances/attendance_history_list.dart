import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/attendance.dart';
import '../../../domain/entities/attendance_month.dart';
import '../../providers/attendance_calendar_provider.dart';
import '../../providers/my_attendances_provider.dart';
import '../member_list/member_list_empty_view.dart';
import '../member_list/member_list_navigation.dart';
import 'attendance_history_filters.dart';
import 'attendance_history_month.dart';

/// The history as a list grouped by month, filtered by type. Older pages
/// load as it scrolls (the screen's scroll controller).
class AttendanceHistoryList extends StatelessWidget {
  final int memberId;
  const AttendanceHistoryList({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<MyAttendancesProvider>();
    final filter = context.watch<AttendanceCalendarProvider>().filter;
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';

    final items = list.items.where((a) => switch (filter) {
          AttendanceFilter.all => true,
          AttendanceFilter.services => a.type == AttendanceTargetType.service,
          AttendanceFilter.events => a.type == AttendanceTargetType.event,
        });
    final groups = <DateTime, List<Attendance>>{};
    for (final a in items) {
      groups.putIfAbsent(AttendanceMonth.startOf(a.date.toLocal()), () => []).add(a);
    }

    Widget body;
    if (list.loading) {
      body = const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
    } else if (list.error != null && list.items.isEmpty) {
      body = Column(children: [
        Text(list.error!, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
        TextButton(onPressed: () => list.refresh(memberId), child: Text(context.tr('Reintentar'))),
      ]);
    } else if (groups.isEmpty) {
      body = MemberListEmptyView(
        icon: Icons.event_available_outlined,
        title: context.tr('Aún no tienes asistencias'),
        subtitle: context.tr('Registra tu asistencia a un evento o servicio'),
        buttonLabel: context.tr('Registrar mi asistencia'),
        onAction: () => openNewAttendanceScreen(context, memberId: memberId),
      );
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final g in groups.entries)
          AttendanceHistoryMonth(
            title: () {
              final raw = DateFormat('MMMM y', lang).format(g.key);
              return raw[0].toUpperCase() + raw.substring(1);
            }(),
            attendances: g.value,
            memberId: memberId,
          ),
        if (list.loadingMore)
          const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const AttendanceHistoryFilters(),
      const SizedBox(height: 8),
      body,
    ]);
  }
}
