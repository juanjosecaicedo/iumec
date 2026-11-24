import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_labeled.dart';
import 'registration_option_card.dart';

/// Gender picker shown as two large cards; validated with the form.
class RegistrationGenderField extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onSelected;

  const RegistrationGenderField({
    super.key,
    required this.value,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const options = [
      ('male', 'Masculino', Icons.male),
      ('female', 'Femenino', Icons.female),
    ];

    return FormField<String>(
      key: const ValueKey('field_gender'),
      initialValue: value,
      validator: (v) => v == null ? context.tr('Requerido') : null,
      builder: (state) => RegistrationLabeled(
        label: context.tr('Género'),
        errorText: state.errorText,
        child: Row(
          children: [
            for (final (i, o) in options.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: RegistrationOptionCard(
                  key: ValueKey('gender_${o.$1}'),
                  icon: o.$3,
                  label: context.tr(o.$2),
                  selected: state.value == o.$1,
                  onTap: () {
                    state.didChange(o.$1);
                    onSelected(o.$1);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
