import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Escribe de {min} a {max} caracteres" when the text is too short or too long.
String? friendLengthError(BuildContext context, String? value, int min, int max) {
  final n = (value ?? '').trim().length;
  if (n >= min && n <= max) return null;
  return context.tr('Escribe de {min} a {max} caracteres').replaceAll('{min}', '$min').replaceAll('{max}', '$max');
}
