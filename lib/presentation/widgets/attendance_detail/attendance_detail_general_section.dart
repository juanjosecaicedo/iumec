import 'package:flutter/material.dart';
import '../../../domain/entities/attendance.dart';
import '../attendance_card.dart';
import 'attendance_info_row.dart';
import 'attendance_info_section.dart';

class AttendanceDetailGeneralSection extends StatelessWidget {
  final Attendance attendance;
  const AttendanceDetailGeneralSection({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    final isEvent = attendance.type == AttendanceTargetType.event;
    final description =
        attendance.event?.description ?? attendance.service?.description;

    return AttendanceInfoSection(
      title: 'Información general',
      children: [
        AttendanceInfoRow(
          icon: Icons.calendar_today_outlined,
          label: 'Fecha',
          value: AttendanceCard.formatDate(attendance.date),
        ),
        AttendanceInfoRow(
          icon: isEvent ? Icons.event_outlined : Icons.groups_outlined,
          label: 'Tipo',
          value: isEvent ? 'Evento' : 'Servicio',
        ),
        if (description != null)
          AttendanceInfoRow(
            icon: Icons.info_outline,
            label: 'Descripción',
            value: description,
          ),
      ],
    );
  }
}

