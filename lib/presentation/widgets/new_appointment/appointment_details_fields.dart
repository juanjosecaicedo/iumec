import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/new_appointment_provider.dart';
import 'appointment_form_helpers.dart';
import 'appointment_virtual_banner.dart';

import '../../../core/l10n/app_strings.dart';
class AppointmentDetailsFields extends StatelessWidget {
  final NewAppointmentProvider provider;
  final AppointmentType selectedType;
  final TextEditingController locationController;
  final TextEditingController notesController;
  final VoidCallback onSubmit;

  const AppointmentDetailsFields({
    super.key,
    required this.provider,
    required this.selectedType,
    required this.locationController,
    required this.notesController,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isSubmitting = provider.status == NewAppointmentStatus.submitting;
    final fieldErrors = provider.fieldErrors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedType == AppointmentType.inPerson) ...[
          const AppointmentSectionLabel('Ubicación'),
          TextField(
            controller: locationController,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              hint: 'Ej: Oficina pastoral',
              icon: Icons.location_on_outlined,
            ),
          ),
          if (fieldErrors['location'] != null)
            AppointmentFieldError(fieldErrors['location']!.first),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        ] else ...[
          const AppointmentVirtualBanner(),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        ],
        const AppointmentSectionLabel('Notas'),
        TextField(
          controller: notesController,
          maxLines: 3,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            hint: 'Cuéntanos en qué podemos ayudarte...',
          ),
        ),
        if (fieldErrors['notes'] != null)
          AppointmentFieldError(fieldErrors['notes']!.first),
        if (provider.error != null)
          AppointmentSubmitErrorBanner(provider.error!),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            child: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(context.tr('Solicitar cita')),
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}
