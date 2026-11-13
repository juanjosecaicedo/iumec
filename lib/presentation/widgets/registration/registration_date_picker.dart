import 'package:material_ui/material_ui.dart';
import '../../../core/utils/registration_formatters.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
Widget buildRegistrationRequiredField(
  Key k,
  TextEditingController c,
  String label,
  IconData icon, {
  TextInputType? keyboardType,
  TextCapitalization capitalization = TextCapitalization.none,
}) => TextFormField(
  key: k,
  controller: c,
  keyboardType: keyboardType,
  textCapitalization: capitalization,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  validator: validateRequiredField,
  decoration: LuminaFaithDesignSystem.fieldDecoration(label: label, icon: icon),
);

Future<void> pickRegistrationDate(
  BuildContext context, {
  required DateTime? current,
  required TextEditingController controller,
  required void Function(DateTime) onPicked,
  DateTime? lastDate,
}) async {
  final effectiveLastDate = lastDate ?? DateTime(2100);
  final now = DateTime.now();
  final defaultInitial = now.isAfter(effectiveLastDate)
      ? effectiveLastDate
      : now;
  final picked = await showDatePicker(
    context: context,
    initialDate: current ?? defaultInitial,
    firstDate: DateTime(1900),
    lastDate: effectiveLastDate,
  );
  if (picked != null) {
    controller.text = formatRegistrationDate(picked);
    onPicked(picked);
  }
}

void showRegistrationChurchPrompt(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(context.tr('Por favor selecciona tu iglesia o sede IUMEC.')),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
