import 'package:flutter/material.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_info_section.dart';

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
            title: 'Notas',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(a.notes!, style: LuminaFaithDesignSystem.bodyMd),
              ),
            ],
          ),
        ],
        if (a.status == AppointmentStatus.rejected &&
            a.rejectionReason != null) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentInfoSection(
            title: 'Motivo de rechazo',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  a.rejectionReason!,
                  style: LuminaFaithDesignSystem.bodyMd.copyWith(
                    color: LuminaFaithDesignSystem.error,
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
            title: 'Motivo de ausencia',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  a.absenceReason!,
                  style: LuminaFaithDesignSystem.bodyMd,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

