import 'package:material_ui/material_ui.dart';
import '../../../core/utils/registration_formatters.dart';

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
