import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_info_section.dart';

import '../../../core/l10n/app_strings.dart';
class AppointmentDetailNotesSection extends StatelessWidget {
  final Appointment appointment;
  const AppointmentDetailNotesSection({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (a.notes != null && a.notes!.isNotEmpty) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: context.tr('Notas'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(a.notes!, style: Theme.of(context).textTheme.bodyMedium!),
              ),
            ],
          ),
        ],
        if (a.status == AppointmentStatus.rejected &&
            a.rejectionReason != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: context.tr('Motivo de rechazo'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  a.rejectionReason!,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (a.status == AppointmentStatus.absent &&
            a.absenceReason != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: context.tr('Motivo de ausencia'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  a.absenceReason!,
                  style: Theme.of(context).textTheme.bodyMedium!,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
