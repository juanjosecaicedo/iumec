import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Required text field of the new-request form.
class PrayerTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String requiredError;
  final int maxLines;

  const PrayerTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.requiredError,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: context.tr(label), border: const OutlineInputBorder()),
      validator: (v) => (v == null || v.trim().isEmpty) ? context.tr(requiredError) : null,
    );
  }
}
