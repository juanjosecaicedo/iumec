import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_info_row.dart';
import 'appointment_info_section.dart';

import '../../../core/l10n/app_strings.dart';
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
            title: context.tr('Responsable'),
            children: [
              AppointmentInfoRow(
                icon: Icons.person_outline,
                label: context.tr('Nombre'),
                value: a.assignee!.fullName,
              ),
              if (a.assignee!.isPastor)
                AppointmentInfoRow(
                  icon: Icons.star_outline,
                  label: context.tr('Rol'),
                  value: 'Pastor',
                ),
            ],
          ),
        ],
        if (a.type == AppointmentType.inPerson && a.location != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: context.tr('Ubicación'),
            children: [
              AppointmentInfoRow(
                icon: Icons.location_on_outlined,
                label: context.tr('Lugar'),
                value: a.location!,
              ),
            ],
          ),
        ],
        if (a.type == AppointmentType.virtual && a.meetingLink != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: context.tr('Enlace de reunión'),
            children: [
              AppointmentInfoRow(
                icon: Icons.link_outlined,
                label: context.tr('Enlace'),
                value: a.meetingLink!,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
