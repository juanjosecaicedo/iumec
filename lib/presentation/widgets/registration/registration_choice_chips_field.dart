import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_labeled.dart';
import 'registration_options.dart';

/// Single-choice chip group that takes part in `Form.validate()`.
/// Selected chip uses the themed active style (soft green + green label).
class RegistrationChoiceChipsField extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final List<RegistrationOption> options;
  final String? value;
  final ValueChanged<String> onSelected;
  final String requiredMessage;

  const RegistrationChoiceChipsField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.options,
    required this.value,
    required this.onSelected,
    this.requiredMessage = 'Requerido',
  });

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: fieldKey,
      initialValue: value,
      validator: (v) => v == null ? context.tr(requiredMessage) : null,
      builder: (state) => RegistrationLabeled(
        label: label,
        errorText: state.errorText,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                key: ValueKey('chip_${option.value}'),
                label: Text(context.tr(option.label)),
                selected: state.value == option.value,
                onSelected: (_) {
                  state.didChange(option.value);
                  onSelected(option.value);
                },
              ),
          ],
        ),
      ),
    );
  }
}
