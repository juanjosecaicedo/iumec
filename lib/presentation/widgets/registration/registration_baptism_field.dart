import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_faith_toggle.dart';
import 'registration_form_controller.dart';

class RegistrationBaptismField extends StatelessWidget {
  final RegistrationFormController ctrl;
  final bool isRequired;
  final VoidCallback onChanged;

  const RegistrationBaptismField({
    super.key,
    required this.ctrl,
    required this.isRequired,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      initialValue: ctrl.baptized,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: isRequired
          ? (value) => value == true ? null : context.tr('Requerido')
          : null,
      builder: (field) {
        final baptized = field.value ?? false;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RegistrationFaithToggle(
              key: const ValueKey('toggle_baptized'),
              icon: Icons.water_drop_outlined,
              title: context.tr('He sido bautizado/a en agua'),
              subtitle: isRequired
                  ? '${context.tr('Bautismo')} · ${context.tr('Requerido')}'
                  : context.tr('Bautismo'),
              value: baptized,
              onChanged: (value) {
                field.didChange(value);
                ctrl.baptized = value;
                if (!value) {
                  ctrl.baptismDate = null;
                  ctrl.baptismDateCtrl.clear();
                }
                onChanged();
              },
            ),
            if (field.hasError) ...[
              const SizedBox(height: 6),
              Text(
                field.errorText!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
