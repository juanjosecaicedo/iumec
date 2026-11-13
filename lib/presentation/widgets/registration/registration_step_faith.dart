import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'registration_date_picker.dart';
import 'registration_dropdown_items.dart';
import 'registration_faith_checkbox.dart';
import 'registration_faith_extra_fields.dart';
import 'registration_form_controller.dart';
import 'registration_form_helpers.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationStepFaith extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepFaith({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('step_2_faith'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RegistrationSectionHeader('Trayectoria de Fe'),
          RegistrationDateField(
            key: const ValueKey('field_membership_date'),
            label: context.tr('Fecha de ingreso a la congregación'),
            controller: ctrl.membershipDateCtrl,
            icon: Icons.calendar_today_outlined,
            onTap: () => pickRegistrationDate(
              context,
              current: ctrl.membershipDate,
              controller: ctrl.membershipDateCtrl,
              onPicked: (d) {
                ctrl.membershipDate = d;
                onChanged();
              },
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          DropdownButtonFormField<String>(
            key: ctrl.statusFieldKey,
            isExpanded: true,
            initialValue: ctrl.status,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Estado del miembro *'),
              icon: Icons.verified_user_outlined,
            ),
            dropdownColor: Theme.of(context).colorScheme.surfaceContainerLowest,
            items: registrationStatusItems(context),
            onChanged: (v) {
              if (v != null) {
                ctrl.status = v;
                onChanged();
              }
            },
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          RegistrationFaithCheckbox(
            value: ctrl.madeDecision,
            title: context.tr('He tomado profesión de fe / decisión por Cristo'),
            onChanged: (v) {
              ctrl.madeDecision = v ?? false;
              if (!ctrl.madeDecision) {
                ctrl.decisionDate = null;
                ctrl.decisionDateCtrl.clear();
              }
              onChanged();
            },
          ),
          if (ctrl.madeDecision) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            RegistrationDateField(
              key: const ValueKey('field_decision_date'),
              label: context.tr('Fecha de la decisión'),
              controller: ctrl.decisionDateCtrl,
              icon: Icons.event_available_outlined,
              onTap: () => pickRegistrationDate(
                context,
                current: ctrl.decisionDate,
                controller: ctrl.decisionDateCtrl,
                onPicked: (d) {
                  ctrl.decisionDate = d;
                  onChanged();
                },
              ),
            ),
          ],
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          RegistrationFaithExtraFields(ctrl: ctrl, onChanged: onChanged),
        ],
      ),
    );
  }
}
