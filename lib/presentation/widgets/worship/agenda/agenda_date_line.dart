import 'package:material_ui/material_ui.dart';
import 'agenda_date_text.dart';

/// Calendar icon followed by "Dom 6 dic · 10:00 a. m.".
class AgendaDateLine extends StatelessWidget {
  final DateTime date;
  const AgendaDateLine(this.date, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
      children: [
        Icon(Icons.calendar_today_outlined, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            agendaDateText(locale, date),
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
