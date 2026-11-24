import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/registration_formatters.dart';
import 'registration_form_controller.dart';
import 'registration_text_input.dart';

/// Step 1 · First and last names.
class RegistrationStepName extends StatelessWidget {
  final RegistrationFormController ctrl;

  const RegistrationStepName({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationTextInput(
          fieldKey: const ValueKey('field_first_name'),
          label: context.tr('Nombres'),
          controller: ctrl.firstName,
          hint: context.tr('Ej. Juan José'),
          icon: Icons.person_outline,
          capitalization: TextCapitalization.words,
          validator: validateRequiredField,
        ),
        const SizedBox(height: 20),
        RegistrationTextInput(
          fieldKey: const ValueKey('field_last_name'),
          label: context.tr('Apellidos'),
          controller: ctrl.lastName,
          hint: context.tr('Ej. Pérez Gómez'),
          icon: Icons.person_outline,
          capitalization: TextCapitalization.words,
          validator: validateRequiredField,
        ),
      ],
    );
  }
}
