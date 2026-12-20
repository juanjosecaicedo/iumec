import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "3 años 2 meses" from an age in months.
String kidAgeText(BuildContext context, int? months) {
  if (months == null) return context.tr('Edad sin registrar');
  final years = months ~/ 12;
  final rest = months % 12;
  if (years == 0) return context.tr('{months} meses').replaceAll('{months}', '$rest');
  return context.tr('{years} años {months} meses').replaceAll('{years}', '$years').replaceAll('{months}', '$rest');
}
