import 'package:material_ui/material_ui.dart';
import '../../../core/utils/appointment_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/new_appointment_provider.dart';
import 'appointment_category_and_type_fields.dart';
import 'appointment_details_fields.dart';
import 'appointment_form_helpers.dart';
import 'appointment_picker_tile.dart';

class AppointmentForm extends StatelessWidget {
  final NewAppointmentProvider provider;
  final AppointmentCategory? selectedCategory;
  final AppointmentType selectedType;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final TextEditingController locationController;
  final TextEditingController notesController;
  final ValueChanged<AppointmentCategory?> onCategoryChanged;
  final ValueChanged<AppointmentType> onTypeChanged;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onSubmit;

  const AppointmentForm({
    super.key,
    required this.provider,
    required this.selectedCategory,
    required this.selectedType,
    required this.selectedDate,
    required this.selectedTime,
    required this.locationController,
    required this.notesController,
    required this.onCategoryChanged,
    required this.onTypeChanged,
    required this.onPickDate,
    required this.onPickTime,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final fieldErrors = provider.fieldErrors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppointmentCategoryAndTypeFields(
          provider: provider,
          selectedCategory: selectedCategory,
          selectedType: selectedType,
          onCategoryChanged: onCategoryChanged,
          onTypeChanged: onTypeChanged,
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        const AppointmentSectionLabel('Fecha'),
        AppointmentPickerTile(
          icon: Icons.calendar_today_outlined,
          label: selectedDate != null
              ? formatAppointmentDate(selectedDate!)
              : 'Seleccionar fecha',
          onTap: onPickDate,
          hasValue: selectedDate != null,
        ),
        if (fieldErrors['scheduled_at'] != null)
          AppointmentFieldError(fieldErrors['scheduled_at']!.first),
        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        const AppointmentSectionLabel('Hora'),
        AppointmentPickerTile(
          icon: Icons.access_time_outlined,
          label: selectedTime != null
              ? selectedTime!.format(context)
              : 'Seleccionar hora',
          onTap: onPickTime,
          hasValue: selectedTime != null,
          loadingSlots: provider.status == NewAppointmentStatus.loadingSlots,
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        AppointmentDetailsFields(
          provider: provider,
          selectedType: selectedType,
          locationController: locationController,
          notesController: notesController,
          onSubmit: onSubmit,
        ),
      ],
    );
  }
}
