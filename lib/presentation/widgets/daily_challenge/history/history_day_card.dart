import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_motion.dart';
import 'history_day_header.dart';
import 'history_question_row.dart';
import 'history_summary.dart';

/// An earlier day: closed, only how it went; open, each of its questions.
class HistoryDayCard extends StatelessWidget {
  final DailyChallengeHistoryDay day;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<DailyChallengeQuestion> onOpen;

  const HistoryDayCard({super.key, required this.day, required this.open, required this.onToggle, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Material(
      color: c.panel,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: c.line)),
      child: AnimatedSize(
        duration: ChallengeMotion.of(context, const Duration(milliseconds: 250)),
        curve: ChallengeMotion.enter,
        alignment: Alignment.topCenter,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          HistoryDayHeader(date: day.date, summary: HistorySummary.of(day), open: open, onTap: onToggle),
          if (open) ...[
            for (final (i, question) in day.questions.indexed)
              GameAnimated(
                GameMove.up,
                delay: Duration(milliseconds: 40 * i),
                child: HistoryQuestionRow(question: question, index: i, onTap: () => onOpen(question)),
              ),
            const SizedBox(height: 4),
          ],
        ]),
      ),
    );
  }
}
