import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/attendance.dart';
import '../attendance_card.dart';
import 'attendance_info_row.dart';
import 'attendance_info_section.dart';

import '../../../core/l10n/app_strings.dart';
class AttendanceDetailGeneralSection extends StatelessWidget {
  final Attendance attendance;
  const AttendanceDetailGeneralSection({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    final isEvent = attendance.type == AttendanceTargetType.event;
    final description =
        attendance.event?.description ?? attendance.service?.description;

    return AttendanceInfoSection(
      title: context.tr('Información general'),
      children: [
        AttendanceInfoRow(
          icon: Icons.calendar_today_outlined,
          label: context.tr('Fecha'),
          value: AttendanceCard.formatDate(attendance.date),
        ),
        AttendanceInfoRow(
          icon: isEvent ? Icons.event_outlined : Icons.groups_outlined,
          label: context.tr('Tipo'),
          value: isEvent ? 'Evento' : 'Servicio',
        ),
        if (description != null)
          AttendanceInfoRow(
            icon: Icons.info_outline,
            label: context.tr('Descripción'),
            value: description,
          ),
      ],
    );
  }
}
