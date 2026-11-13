import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/appointment.dart';
import '../appointment_card.dart';
import 'appointment_info_row.dart';
import 'appointment_info_section.dart';
import 'appointment_status_badge.dart';

import '../../../core/l10n/app_strings.dart';
class AppointmentDetailGeneralSection extends StatelessWidget {
  final Appointment appointment;
  const AppointmentDetailGeneralSection({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return AppointmentInfoSection(
      title: context.tr('Información general'),
      children: [
        AppointmentInfoRow(
          icon: Icons.calendar_today_outlined,
          label: context.tr('Fecha y hora'),
          value: AppointmentCard.formatDate(appointment.scheduledAt),
        ),
        AppointmentInfoRow(
          icon: Icons.category_outlined,
          label: context.tr('Categoría'),
          value: appointment.category?.name ?? '—',
          dotColor: appointment.category?.color,
        ),
        AppointmentInfoRow(
          icon: appointment.type == AppointmentType.inPerson
              ? Icons.location_on_outlined
              : Icons.videocam_outlined,
          label: context.tr('Tipo'),
          value: appointment.typeLabel,
        ),
        AppointmentInfoRow(
          icon: Icons.info_outline,
          label: context.tr('Estado'),
          valueWidget: AppointmentStatusBadge(
            status: appointment.status,
            label: appointment.statusLabel,
          ),
        ),
      ],
    );
  }
}
