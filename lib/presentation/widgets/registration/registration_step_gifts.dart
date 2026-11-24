import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../skills_input_field.dart';
import 'registration_form_controller.dart';
import 'registration_labeled.dart';
import 'registration_text_input.dart';

/// Step 7 · Skills / spiritual gifts and notes or prayer requests.
class RegistrationStepGifts extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepGifts({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationLabeled(
          label: context.tr('Habilidades y dones'),
          optional: true,
          child: SkillsInputField(
            key: const ValueKey('field_skills'),
            controller: ctrl.skillsCtrl,
            skills: ctrl.skills,
            onChanged: (updated) {
              ctrl.skills = updated;
              onChanged();
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          context.tr('Ej.: Música · Niños · Logística · Medios · Intercesión'),
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        RegistrationTextInput(
          fieldKey: const ValueKey('field_notes'),
          label: context.tr('Notas o peticiones'),
          controller: ctrl.notes,
          hint: context.tr('¿Algo que quieras contarnos o por lo que oremos?'),
          optional: true,
          maxLines: 4,
          capitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
