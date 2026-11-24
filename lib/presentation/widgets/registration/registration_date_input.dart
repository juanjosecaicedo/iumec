import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'registration_date_picker.dart';
import 'registration_labeled.dart';

/// Labeled, read-only date field that opens the date picker on tap.
class RegistrationDateInput extends StatelessWidget {
  final Key? fieldKey;
  final String label;
  final TextEditingController controller;
  final DateTime? current;
  final ValueChanged<DateTime> onPicked;
  final bool isRequired;
  final DateTime? lastDate;

  const RegistrationDateInput({
    super.key,
    this.fieldKey,
    required this.label,
    required this.controller,
    required this.current,
    required this.onPicked,
    this.isRequired = false,
    this.lastDate,
  });

  @override
  Widget build(BuildContext context) {
    return RegistrationLabeled(
      label: label,
      optional: !isRequired,
      child: TextFormField(
        key: fieldKey,
        controller: controller,
        readOnly: true,
        onTap: () => pickRegistrationDate(
          context,
          current: current,
          controller: controller,
          lastDate: lastDate,
          onPicked: onPicked,
        ),
        autovalidateMode: isRequired
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        validator: isRequired
            ? (v) => (v == null || v.trim().isEmpty)
                  ? context.tr('Requerido')
                  : null
            : null,
        decoration: LuminaFaithDesignSystem.fieldDecoration(
          hint: context.tr('Selecciona una fecha'),
          icon: Icons.calendar_today_outlined,
          suffixIcon: const Icon(Icons.expand_more),
          context: context,
        ),
      ),
    );
  }
}
