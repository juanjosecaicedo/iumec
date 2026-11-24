import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'registration_labeled.dart';

/// Labeled text field used across the onboarding. Validator messages are
/// Spanish source strings and get translated here.
class RegistrationTextInput extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final bool optional;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final int maxLines;

  const RegistrationTextInput({
    super.key,
    this.fieldKey,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.optional = false,
    this.validator,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final validate = validator;

    return RegistrationLabeled(
      label: label,
      optional: optional,
      child: TextFormField(
        key: fieldKey,
        controller: controller,
        keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
        textCapitalization: capitalization,
        minLines: maxLines > 1 ? maxLines : null,
        maxLines: maxLines,
        textInputAction:
            maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
        autovalidateMode: validate != null
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        validator: validate == null
            ? null
            : (v) {
                final error = validate(v);
                return error == null ? null : context.tr(error);
              },
        decoration: LuminaFaithDesignSystem.fieldDecoration(
          hint: hint,
          icon: icon,
          context: context,
        ),
      ),
    );
  }
}
