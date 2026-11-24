import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/registration_formatters.dart';
import '../../../design_system.dart';
import 'registration_country_picker.dart';
import 'registration_form_controller.dart';
import 'registration_labeled.dart';

/// Phone / WhatsApp input with a country dial-code selector on the left.
class RegistrationPhoneInput extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationPhoneInput({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final country = ctrl.selectedCountry;

    return RegistrationLabeled(
      label: context.tr('Teléfono / WhatsApp'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
            child: InkWell(
              borderRadius:
                  BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              onTap: () => showRegistrationCountryPicker(
                context,
                selectedCountry: country,
                onSelected: (c) {
                  ctrl.selectedCountry = c;
                  onChanged();
                },
              ),
              child: SizedBox(
                height: 52,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Text(
                        '${country.flag} ${country.dialCode}',
                        style: const TextStyle(fontSize: 15),
                      ),
                      Icon(Icons.expand_more, size: 18, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              key: const ValueKey('field_phone'),
              controller: ctrl.phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) {
                final error = validateRegistrationPhone(v);
                return error == null ? null : context.tr(error);
              },
              decoration: LuminaFaithDesignSystem.fieldDecoration(
                hint: '300 000 0000',
                context: context,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
