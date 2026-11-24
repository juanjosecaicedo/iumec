import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_date_input.dart';
import 'registration_faith_toggle.dart';
import 'registration_form_controller.dart';

/// Profession of faith and water baptism toggles; each reveals an optional
/// date field when turned on.
class RegistrationFaithMilestones extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationFaithMilestones({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationFaithToggle(
          key: const ValueKey('toggle_made_decision'),
          icon: Icons.favorite_border,
          title: context.tr('He tomado una decisión por Cristo'),
          subtitle: context.tr('Profesión de fe'),
          value: ctrl.madeDecision,
          onChanged: (v) {
            ctrl.madeDecision = v;
            if (!v) {
              ctrl.decisionDate = null;
              ctrl.decisionDateCtrl.clear();
            }
            onChanged();
          },
        ),
        if (ctrl.madeDecision) ...[
          const SizedBox(height: 12),
          RegistrationDateInput(
            fieldKey: const ValueKey('field_decision_date'),
            label: context.tr('Fecha de la decisión'),
            controller: ctrl.decisionDateCtrl,
            current: ctrl.decisionDate,
            onPicked: (d) {
              ctrl.decisionDate = d;
              onChanged();
            },
          ),
        ],
        const SizedBox(height: 10),
        RegistrationFaithToggle(
          key: const ValueKey('toggle_baptized'),
          icon: Icons.water_drop_outlined,
          title: context.tr('He sido bautizado/a en agua'),
          subtitle: context.tr('Bautismo'),
          value: ctrl.baptized,
          onChanged: (v) {
            ctrl.baptized = v;
            if (!v) {
              ctrl.baptismDate = null;
              ctrl.baptismDateCtrl.clear();
            }
            onChanged();
          },
        ),
        if (ctrl.baptized) ...[
          const SizedBox(height: 12),
          RegistrationDateInput(
            fieldKey: const ValueKey('field_baptism_date'),
            label: context.tr('Fecha de bautismo'),
            controller: ctrl.baptismDateCtrl,
            current: ctrl.baptismDate,
            onPicked: (d) {
              ctrl.baptismDate = d;
              onChanged();
            },
          ),
        ],
      ],
    );
  }
}
