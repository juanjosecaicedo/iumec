import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'registration_date_picker.dart';
import 'registration_dropdown_items.dart';
import 'registration_form_controller.dart';
import 'registration_form_helpers.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationPersonalExtraFields extends StatelessWidget {
  final RegistrationFormController ctrl;
  final bool isWide;
  final VoidCallback onChanged;

  const RegistrationPersonalExtraFields({
    super.key,
    required this.ctrl,
    required this.isWide,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RegistrationResponsiveRow(
          isWide: isWide,
          children: [
            RegistrationDateField(
              key: const ValueKey('field_birth_date'),
              label: context.tr('Fecha de nacimiento *'),
              controller: ctrl.birthDateCtrl,
              icon: Icons.cake_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              onTap: () => pickRegistrationDate(
                context,
                current: ctrl.birthDate,
                controller: ctrl.birthDateCtrl,
                lastDate: DateTime.now(),
                onPicked: (d) {
                  ctrl.birthDate = d;
                  onChanged();
                },
              ),
            ),
            DropdownButtonFormField<String>(
              key: const ValueKey('field_gender'),
              initialValue: ctrl.gender,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) => v == null ? 'Requerido' : null,
              decoration: LuminaFaithDesignSystem.fieldDecoration(
                label: context.tr('Género *'),
                icon: Icons.wc_outlined,
              ),
              dropdownColor: Theme.of(context).colorScheme.surfaceContainerLowest,
              items: registrationGenderItems(context),
              onChanged: (v) {
                ctrl.gender = v;
                onChanged();
              },
            ),
          ],
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        DropdownButtonFormField<String>(
          key: const ValueKey('field_marital_status'),
          initialValue: ctrl.maritalStatus,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (v) => v == null ? 'Selecciona tu estado civil' : null,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Estado civil *'),
            icon: Icons.favorite_outline,
          ),
          dropdownColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          items: registrationMaritalItems(context),
          onChanged: (v) {
            ctrl.maritalStatus = v;
            onChanged();
          },
        ),
      ],
    );
  }
}
