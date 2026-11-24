import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_church_picker.dart';
import 'registration_form_controller.dart';
import 'registration_labeled.dart';

/// Step 5 · Local church (sede), validated with the form.
class RegistrationStepChurch extends StatelessWidget {
  final RegistrationFormController ctrl;
  final VoidCallback onChanged;

  const RegistrationStepChurch({
    super.key,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: const ValueKey('field_church'),
      initialValue: ctrl.selectedChurchId,
      validator: (v) => v == null ? context.tr('Selecciona tu iglesia') : null,
      builder: (state) => RegistrationLabeled(
        label: context.tr('Iglesia local'),
        errorText: state.errorText,
        child: RegistrationChurchPicker(
          selectedId: state.value,
          onSelected: (church) {
            state.didChange(church.id);
            ctrl.selectedChurchId = church.id;
            ctrl.selectedChurchName = church.name;
            onChanged();
          },
        ),
      ),
    );
  }
}
