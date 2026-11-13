import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/new_appointment_provider.dart';
import 'appointment_form_helpers.dart';

import '../../../core/l10n/app_strings.dart';
class AppointmentCategoryAndTypeFields extends StatelessWidget {
  final NewAppointmentProvider provider;
  final AppointmentCategory? selectedCategory;
  final AppointmentType selectedType;
  final ValueChanged<AppointmentCategory?> onCategoryChanged;
  final ValueChanged<AppointmentType> onTypeChanged;

  const AppointmentCategoryAndTypeFields({
    super.key,
    required this.provider,
    required this.selectedCategory,
    required this.selectedType,
    required this.onCategoryChanged,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fieldErrors = provider.fieldErrors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppointmentSectionLabel('Categoría'),
        DropdownButtonFormField<AppointmentCategory>(
          initialValue: selectedCategory,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            hint: 'Selecciona una categoría',
          ),
          items: provider.categories
              .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
              .toList(),
          onChanged: onCategoryChanged,
        ),
        if (fieldErrors['appointment_category_id'] != null)
          AppointmentFieldError(fieldErrors['appointment_category_id']!.first),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        AppointmentSectionLabel('Tipo de cita'),
        SegmentedButton<AppointmentType>(
          segments: [
            ButtonSegment(
              value: AppointmentType.inPerson,
              label: Text(context.tr('Presencial')),
              icon: Icon(Icons.location_on_outlined),
            ),
            ButtonSegment(
              value: AppointmentType.virtual,
              label: Text(context.tr('Virtual')),
              icon: Icon(Icons.videocam_outlined),
            ),
          ],
          selected: {selectedType},
          onSelectionChanged: (s) => onTypeChanged(s.first),
        ),
      ],
    );
  }
}
