import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'registration_date_picker.dart';
import 'registration_dropdown_items.dart';
import 'registration_form_controller.dart';
import 'registration_form_helpers.dart';
import 'registration_personal_extra_fields.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationStepPersonal extends StatelessWidget {
  final RegistrationFormController ctrl;
  final bool isWide;
  final VoidCallback onChanged;

  const RegistrationStepPersonal({
    super.key,
    required this.ctrl,
    required this.isWide,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('step_0_personal'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RegistrationSectionHeader('Identificación Básica'),
          RegistrationResponsiveRow(
            isWide: isWide,
            children: [
              buildRegistrationRequiredField(
                const ValueKey('field_first_name'),
                ctrl.firstName,
                'Nombres *',
                Icons.person_outline,
                capitalization: TextCapitalization.words,
              ),
              buildRegistrationRequiredField(
                const ValueKey('field_last_name'),
                ctrl.lastName,
                'Apellidos *',
                Icons.person_outline,
                capitalization: TextCapitalization.words,
              ),
            ],
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          RegistrationResponsiveRow(
            isWide: isWide,
            children: [
              DropdownButtonFormField<String>(
                key: const ValueKey('field_doc_type'),
                isExpanded: true,
                initialValue: ctrl.documentType,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (v) => v == null ? 'Requerido' : null,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  label: context.tr('Tipo de documento *'),
                  icon: Icons.badge_outlined,
                ),
                dropdownColor: Theme.of(context).colorScheme.surfaceContainerLowest,
                items: registrationDocTypeItems(context),
                onChanged: (v) {
                  ctrl.documentType = v;
                  onChanged();
                },
              ),
              buildRegistrationRequiredField(
                const ValueKey('field_doc_number'),
                ctrl.documentNumber,
                'Número de documento *',
                Icons.numbers_outlined,
                keyboardType: ctrl.documentType == 'passport'
                    ? TextInputType.text
                    : TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          RegistrationPersonalExtraFields(
            ctrl: ctrl,
            isWide: isWide,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
