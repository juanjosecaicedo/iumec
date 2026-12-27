import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../challenge_labels.dart';
import '../motion/challenge_motion.dart';
import 'history_day_sun.dart';
import 'history_summary.dart';

/// A day before opening it: its sun, the date, how it went and what is left
/// to practice.
class HistoryDayHeader extends StatelessWidget {
  final DateTime date;
  final HistorySummary summary;
  final bool open;
  final VoidCallback onTap;

  const HistoryDayHeader({super.key, required this.date, required this.summary, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final right = context
        .tr(summary.total == 1 ? '{done} de 1 acierto' : '{done} de {total} aciertos')
        .replaceAll('{done}', '${summary.right}')
        .replaceAll('{total}', '${summary.total}');

    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            HistoryDaySun(share: summary.share),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(ChallengeLabels.day(context, date), style: GamePalette.text(16, weight: FontWeight.w700, height: 21 / 16, color: c.ink)),
                Text('$right · +${summary.points} pts', style: GamePalette.text(13, height: 18 / 13, color: c.muted)),
                if (summary.pending > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: c.tag, borderRadius: BorderRadius.circular(99)),
                    child: Text(
                      context.tr('{n} por practicar').replaceAll('{n}', '${summary.pending}'),
                      style: GamePalette.text(13, weight: FontWeight.w700, color: c.onTag),
                    ),
                  ),
              ]),
            ),
            const SizedBox(width: 12),
            AnimatedRotation(
              turns: open ? .5 : 0,
              duration: ChallengeMotion.of(context, const Duration(milliseconds: 250)),
              child: Icon(Icons.keyboard_arrow_down_rounded, size: 26, color: c.ink),
            ),
          ]),
        ),
      ),
    );
  }
}
