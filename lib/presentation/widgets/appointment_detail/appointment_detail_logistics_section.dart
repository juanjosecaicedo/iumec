import 'package:flutter/material.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_info_row.dart';
import 'appointment_info_section.dart';

class AppointmentDetailLogisticsSection extends StatelessWidget {
  final Appointment appointment;
  const AppointmentDetailLogisticsSection({
    super.key,
    required this.appointment,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (a.assignee != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: 'Responsable',
            children: [
              AppointmentInfoRow(
                icon: Icons.person_outline,
                label: 'Nombre',
                value: a.assignee!.fullName,
              ),
              if (a.assignee!.isPastor)
                const AppointmentInfoRow(
                  icon: Icons.star_outline,
                  label: 'Rol',
                  value: 'Pastor',
                ),
            ],
          ),
        ],
        if (a.type == AppointmentType.inPerson && a.location != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: 'Ubicación',
            children: [
              AppointmentInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Lugar',
                value: a.location!,
              ),
            ],
          ),
        ],
        if (a.type == AppointmentType.virtual && a.meetingLink != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: 'Enlace de reunión',
            children: [
              AppointmentInfoRow(
                icon: Icons.link_outlined,
                label: 'Enlace',
                value: a.meetingLink!,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

