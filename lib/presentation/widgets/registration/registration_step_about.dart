import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_choice_chips_field.dart';
import 'registration_form_controller.dart';
import 'registration_gender_field.dart';
import 'registration_options.dart';

/// Step 3 · Gender (cards) and marital status (chips).
class RegistrationStepAbout extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepAbout({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationGenderField(
          value: ctrl.gender,
          onSelected: (v) {
            ctrl.gender = v;
            onChanged();
          },
        ),
        const SizedBox(height: 24),
        RegistrationChoiceChipsField(
          fieldKey: const ValueKey('field_marital_status'),
          label: context.tr('Estado civil'),
          options: registrationMaritalStatuses,
          value: ctrl.maritalStatus,
          requiredMessage: 'Selecciona tu estado civil',
          onSelected: (v) {
            ctrl.maritalStatus = v;
            onChanged();
          },
        ),
      ],
    );
  }
}
