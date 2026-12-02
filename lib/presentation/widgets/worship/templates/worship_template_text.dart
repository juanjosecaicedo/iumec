import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_reminder_rule.dart';
import '../../../../../domain/entities/worship_template.dart';

String _count(BuildContext c, int n, String one, String many) =>
    '$n ${c.tr(n == 1 ? one : many)}';

/// "3 momentos · 2 puestos".
String worshipTemplateSummary(BuildContext context, WorshipTemplate t) =>
    '${_count(context, t.moments.length, 'momento', 'momentos')} · '
    '${_count(context, t.slots.length, 'puesto', 'puestos')}';

/// "3 días antes", "1 día antes" or "El mismo día".
String worshipReminderDays(BuildContext context, int days) => days == 0
    ? context.tr('El mismo día')
    : '${_count(context, days, 'día', 'días')} ${context.tr('antes')}';

String worshipReminderAudience(
  BuildContext context,
  WorshipReminderAudience audience,
) => context.tr(
  audience == WorshipReminderAudience.pending
      ? 'Solo a quienes no han respondido'
      : 'A todos los programados',
);

/// "3 días antes · 6:00 p. m. · Solo a quienes no han respondido".
String worshipReminderSummary(BuildContext context, WorshipReminderRule r) {
  final time = MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay(hour: r.hour, minute: r.minute));
  return '${worshipReminderDays(context, r.daysBefore)} · $time · '
      '${worshipReminderAudience(context, r.audience)}';
}
