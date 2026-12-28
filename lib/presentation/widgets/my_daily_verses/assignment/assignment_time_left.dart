import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';

/// "Faltan 2 días y 14 horas".
String assignmentTimeLeft(BuildContext context, String? deadlineIso) {
  final left = DailyVerseDates.remaining(deadlineIso);
  if (left == null) return context.tr('El plazo ya venció');
  final (days, hours) = left;
  return context
      .tr(days > 0 ? 'Faltan {d} días y {h} horas' : 'Faltan {h} horas')
      .replaceAll('{d}', '$days')
      .replaceAll('{h}', '$hours');
}
