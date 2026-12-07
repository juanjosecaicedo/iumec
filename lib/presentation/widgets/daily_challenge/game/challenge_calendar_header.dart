import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The month name, how many days were answered or covered, and the arrows.
class ChallengeCalendarHeader extends StatelessWidget {
  final DateTime month;
  final int answered;
  final int frozen;
  final ValueChanged<DateTime> onMonthChanged;

  const ChallengeCalendarHeader({
    super.key,
    required this.month,
    required this.answered,
    required this.frozen,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final summary = [
      context.tr(answered == 1 ? '1 día' : '{n} días').replaceAll('{n}', '$answered'),
      if (frozen > 0) context.tr(frozen == 1 ? '1 protegido' : '{n} protegidos').replaceAll('{n}', '$frozen'),
    ].join(' · ');

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title(context), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(summary, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
          ),
        ),
        // Both arrows use the same glyph: chevron_left_rounded came out empty on devices.
        IconButton(
          tooltip: context.tr('Mes anterior'),
          icon: Transform.flip(flipX: true, child: const Icon(Icons.chevron_right_rounded)),
          onPressed: () => onMonthChanged(DateTime(month.year, month.month - 1)),
        ),
        IconButton(
          tooltip: context.tr('Mes siguiente'),
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: isCurrent ? null : () => onMonthChanged(DateTime(month.year, month.month + 1)),
        ),
      ],
    );
  }

  /// "Diciembre" this year, "Noviembre de 2025" otherwise.
  String _title(BuildContext context) {
    final text = month.year == DateTime.now().year
        ? MaterialLocalizations.of(context).formatMonthYear(month).split(' ').first
        : MaterialLocalizations.of(context).formatMonthYear(month);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }
}
