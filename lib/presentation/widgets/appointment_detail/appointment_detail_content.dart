import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_detail_cancel_button.dart';
import 'appointment_detail_general_section.dart';
import 'appointment_detail_hero.dart';
import 'appointment_detail_logistics_section.dart';
import 'appointment_detail_notes_section.dart';

class AppointmentDetailContent extends StatelessWidget {
  final Appointment appointment;
  final bool isCancelling;
  final VoidCallback onCancel;

  const AppointmentDetailContent({
    super.key,
    required this.appointment,
    required this.isCancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppointmentDetailHero(appointment: appointment),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentDetailGeneralSection(appointment: appointment),
          AppointmentDetailLogisticsSection(appointment: appointment),
          AppointmentDetailNotesSection(appointment: appointment),
          if (appointment.isCancellable) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            AppointmentDetailCancelButton(
              isCancelling: isCancelling,
              onCancel: onCancel,
            ),
          ],
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
        ],
      ),
    );
  }
}
