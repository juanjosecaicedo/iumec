import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/registration_formatters.dart';
import 'registration_form_controller.dart';
import 'registration_phone_input.dart';
import 'registration_text_input.dart';

/// Step 4 · Email, phone / WhatsApp and (optional) address.
class RegistrationStepContact extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepContact({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationTextInput(
          fieldKey: const ValueKey('field_email'),
          label: context.tr('Correo electrónico'),
          controller: ctrl.email,
          hint: context.tr('tucorreo@ejemplo.com'),
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          validator: validateRegistrationEmail,
        ),
        const SizedBox(height: 20),
        RegistrationPhoneInput(ctrl: ctrl, onChanged: onChanged),
        const SizedBox(height: 20),
        RegistrationTextInput(
          fieldKey: const ValueKey('field_address'),
          label: context.tr('Dirección de residencia'),
          controller: ctrl.address,
          hint: context.tr('Calle, número, barrio'),
          icon: Icons.location_on_outlined,
          optional: true,
          capitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
