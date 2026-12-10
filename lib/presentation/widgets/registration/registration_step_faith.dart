import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_date_input.dart';
import 'registration_faith_milestones.dart';
import 'registration_form_controller.dart';
import 'registration_status_selector.dart';

/// Step 6 · Faith milestones, membership date and member status.
class RegistrationStepFaith extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;
  final bool requireBaptism;

  const RegistrationStepFaith({
    super.key,
    required this.ctrl,
    required this.onChanged,
    required this.requireBaptism,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationFaithMilestones(
          ctrl: ctrl,
          onChanged: onChanged,
          requireBaptism: requireBaptism,
        ),
        const SizedBox(height: 20),
        RegistrationDateInput(
          fieldKey: const ValueKey('field_membership_date'),
          label: context.tr('¿Desde cuándo te congregas?'),
          controller: ctrl.membershipDateCtrl,
          current: ctrl.membershipDate,
          lastDate: DateTime.now(),
          onPicked: (d) {
            ctrl.membershipDate = d;
            onChanged();
          },
        ),
        const SizedBox(height: 20),
        RegistrationStatusSelector(
          value: ctrl.status,
          onChanged: (v) {
            ctrl.status = v;
            onChanged();
          },
        ),
      ],
    );
  }
}
