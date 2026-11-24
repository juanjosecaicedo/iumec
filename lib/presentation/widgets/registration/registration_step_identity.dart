import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/registration_formatters.dart';
import 'registration_choice_chips_field.dart';
import 'registration_date_input.dart';
import 'registration_form_controller.dart';
import 'registration_options.dart';
import 'registration_text_input.dart';

/// Step 2 · Document type, document number and birth date.
class RegistrationStepIdentity extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepIdentity({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationChoiceChipsField(
          fieldKey: const ValueKey('field_doc_type'),
          label: context.tr('Tipo de documento'),
          options: registrationDocTypes,
          value: ctrl.documentType,
          requiredMessage: 'Selecciona el tipo de documento',
          onSelected: (v) {
            ctrl.documentType = v;
            onChanged();
          },
        ),
        const SizedBox(height: 20),
        RegistrationTextInput(
          fieldKey: const ValueKey('field_doc_number'),
          label: context.tr('Número de documento'),
          controller: ctrl.documentNumber,
          hint: context.tr('Ej. 1112345678'),
          icon: Icons.tag,
          keyboardType: ctrl.documentType == 'passport'
              ? TextInputType.text
              : TextInputType.number,
          validator: validateRequiredField,
        ),
        const SizedBox(height: 20),
        RegistrationDateInput(
          fieldKey: const ValueKey('field_birth_date'),
          label: context.tr('Fecha de nacimiento'),
          controller: ctrl.birthDateCtrl,
          current: ctrl.birthDate,
          isRequired: true,
          lastDate: DateTime.now(),
          onPicked: (d) {
            ctrl.birthDate = d;
            onChanged();
          },
        ),
      ],
    );
  }
}
