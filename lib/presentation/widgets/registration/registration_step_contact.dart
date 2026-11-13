import 'package:material_ui/material_ui.dart';
import '../../../core/utils/registration_formatters.dart';
import '../../../design_system.dart';
import '../church_selector_field.dart';
import 'registration_country_picker.dart';
import 'registration_country_prefix.dart';
import 'registration_form_controller.dart';
import 'registration_form_helpers.dart';

import '../../../core/l10n/app_strings.dart';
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
    return KeyedSubtree(
      key: const ValueKey('step_1_contact'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RegistrationSectionHeader('Información de Contacto'),
          TextFormField(
            key: const ValueKey('field_email'),
            controller: ctrl.email,
            keyboardType: TextInputType.emailAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validateRegistrationEmail,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Correo electrónico *'),
              icon: Icons.mail_outline,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          TextFormField(
            key: const ValueKey('field_phone'),
            controller: ctrl.phone,
            keyboardType: TextInputType.phone,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validateRegistrationPhone,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Teléfono / WhatsApp *'),
              hint: '300 000 0000',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefix: RegistrationCountryPrefix(
                selectedCountry: ctrl.selectedCountry,
                onTap: () => showRegistrationCountryPicker(
                  context,
                  selectedCountry: ctrl.selectedCountry,
                  onSelected: (c) {
                    ctrl.selectedCountry = c;
                    onChanged();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          TextFormField(
            key: const ValueKey('field_address'),
            controller: ctrl.address,
            textCapitalization: TextCapitalization.sentences,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Dirección de residencia'),
              icon: Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          const RegistrationSectionHeader('Sede IUMEC'),
          ChurchSelectorField(
            key: const ValueKey('field_church'),
            initialValue: ctrl.selectedChurchId,
            initialName: ctrl.selectedChurchName,
            validator: (v) => v == null ? 'Selecciona tu iglesia' : null,
            onChanged: (v) {
              ctrl.selectedChurchId = v;
              onChanged();
            },
            onNameChanged: (name) {
              ctrl.selectedChurchName = name;
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}
