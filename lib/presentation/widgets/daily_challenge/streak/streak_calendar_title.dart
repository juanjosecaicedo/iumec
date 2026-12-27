import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';

/// The month, since when the streak runs (or how many days were answered)
/// and the arrows to the other months.
class StreakCalendarTitle extends StatelessWidget {
  final DateTime month;
  final DateTime? start;
  final List<ChallengeStreakDay> days;
  final ValueChanged<DateTime> onMonth;

  const StreakCalendarTitle({super.key, required this.month, required this.start, required this.days, required this.onMonth});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final now = DateTime.now();
    final language = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final name = DateFormat(month.year == now.year ? 'MMMM' : 'MMMM y', language).format(month);
    final answered = days.where((d) => d.state == 'answered').length;
    final note = start != null
        ? context.tr('Racha desde el {n}').replaceAll('{n}', '${start!.day}')
        : context.tr(answered == 1 ? '1 día' : '{n} días').replaceAll('{n}', '$answered');

    return Row(children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(name[0].toUpperCase() + name.substring(1), style: GamePalette.text(17, weight: FontWeight.w800, color: c.ink)),
        ),
      ),
      Text(note, style: GamePalette.text(13, color: c.muted)),
      // Both arrows use the same glyph: chevron_left_rounded came out empty on devices.
      IconButton(
        tooltip: context.tr('Mes anterior'),
        icon: Transform.flip(flipX: true, child: Icon(Icons.chevron_right_rounded, color: c.ink)),
        onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
      ),
      IconButton(
        tooltip: context.tr('Mes siguiente'),
        icon: const Icon(Icons.chevron_right_rounded),
        color: c.ink,
        onPressed: month.year == now.year && month.month == now.month ? null : () => onMonth(DateTime(month.year, month.month + 1)),
      ),
    ]);
  }
}
