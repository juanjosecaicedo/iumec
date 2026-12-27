import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../adaptive/challenge_breakpoints.dart';
import 'review_answer.dart';
import 'review_button.dart';
import 'review_note.dart';
import 'review_passage.dart';
import 'review_stats.dart';

/// Below the verdict: the question, what the member answered, the note to
/// meditate on and, unless it was practice, their streak and points.
class ReviewPanel extends StatelessWidget {
  final DailyChallengeQuestion question;
  final DailyChallengeAnswer answer;
  final DailyChallengeStats stats;
  final bool ranking;
  final int playId;

  const ReviewPanel({super.key, required this.question, required this.answer, required this.stats, required this.ranking, required this.playId});

  Widget _up(Widget child) => GameAnimated(GameMove.up, playId: playId, child: child);

  @override
  Widget build(BuildContext context) {
    final wide = ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width);
    final gap = SizedBox(height: wide ? 14 : 12);
    final passage = answer.passage;
    final selected = question.optionById(answer.selectedOptionId);
    final correct = answer.isCorrect ? null : question.optionById(answer.correctOptionId);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
        header: true,
        child: Text(question.title, style: GamePalette.title(wide ? 26 : 20, height: 1.3, color: GamePalette.of(context).ink)),
      ),
      if (passage != null) ...[
        gap,
        _up(ReviewPassage(answer: passage, version: question.passage?.version)),
      ] else ...[
        if (selected != null) ...[gap, _up(ReviewAnswer(label: 'Tu respuesta', option: selected, right: answer.isCorrect))],
        if (correct != null) ...[gap, _up(ReviewAnswer(label: 'Respuesta correcta', option: correct, right: true))],
      ],
      if (ReviewNote.has(answer)) ...[gap, ReviewNote(answer: answer)],
      if (!answer.isPractice) ...[gap, ReviewStats(stats: stats, showRank: ranking)],
      gap,
      ReviewButton(ranking: ranking && !answer.isPractice),
    ]);
  }
}
