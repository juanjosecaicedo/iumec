import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../member_list/member_list_navigation.dart';

/// One month of the list: its name, how many attendances, and a compact row
/// per attendance (weekday, day, title, type) that opens its detail.
class AttendanceHistoryMonth extends StatelessWidget {
  final String title;
  final List<Attendance> attendances;
  final int memberId;

  const AttendanceHistoryMonth({
    super.key,
    required this.title,
    required this.attendances,
    required this.memberId,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface))),
          Text('${attendances.length} ${context.tr('asistencias')}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
        const SizedBox(height: 8),
        Material(
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: cs.outlineVariant)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < attendances.length; i++) ...[
              if (i > 0) Divider(height: 1, color: cs.outlineVariant),
              ListTile(
                onTap: () => openAttendanceDetailScreen(context, attendanceId: attendances[i].id, memberId: memberId),
                leading: SizedBox(
                  width: 44,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(
                      DateFormat.E(lang).format(attendances[i].date.toLocal()).toUpperCase(),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
                    ),
                    Text(
                      '${attendances[i].date.toLocal().day}',
                      style: TextStyle(fontSize: 20, height: 1.15, fontWeight: FontWeight.w700, color: cs.onSurface),
                    ),
                  ]),
                ),
                title: Text(attendances[i].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(attendances[i].type == AttendanceTargetType.service
                    ? context.tr('Servicio')
                    : context.tr('Evento')),
                trailing: CircleAvatar(
                  radius: 13,
                  backgroundColor: cs.primaryContainer,
                  child: Icon(Icons.check, size: 15, color: cs.primary),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
