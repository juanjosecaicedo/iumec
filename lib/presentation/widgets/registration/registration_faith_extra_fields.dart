import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../skills_input_field.dart';
import 'registration_date_picker.dart';
import 'registration_faith_checkbox.dart';
import 'registration_form_controller.dart';
import 'registration_form_helpers.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationFaithExtraFields extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationFaithExtraFields({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RegistrationFaithCheckbox(
          value: ctrl.baptized,
          title: context.tr('He sido bautizado/a en agua'),
          onChanged: (v) {
            ctrl.baptized = v ?? false;
            if (!ctrl.baptized) {
              ctrl.baptismDate = null;
              ctrl.baptismDateCtrl.clear();
            }
            onChanged();
          },
        ),
        if (ctrl.baptized) ...[
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          RegistrationDateField(
            key: const ValueKey('field_baptism_date'),
            label: context.tr('Fecha de bautismo'),
            controller: ctrl.baptismDateCtrl,
            icon: Icons.water_outlined,
            onTap: () => pickRegistrationDate(
              context,
              current: ctrl.baptismDate,
              controller: ctrl.baptismDateCtrl,
              onPicked: (d) {
                ctrl.baptismDate = d;
                onChanged();
              },
            ),
          ),
        ],
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        const RegistrationSectionHeader('Habilidades y Dones (Opcional)'),
        SkillsInputField(
          key: const ValueKey('field_skills'),
          controller: ctrl.skillsCtrl,
          skills: ctrl.skills,
          onChanged: (updated) {
            ctrl.skills = updated;
            onChanged();
          },
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        const RegistrationSectionHeader('Notas o Peticiones (Opcional)'),
        TextFormField(
          key: const ValueKey('field_notes'),
          controller: ctrl.notes,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Notas adicionales'),
            hint: 'Petición especial o información adicional...',
            icon: Icons.notes_outlined,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
