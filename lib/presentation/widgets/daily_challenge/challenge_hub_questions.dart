import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../../domain/entities/daily_challenge_summary.dart';
import '../../screens/daily_challenge/daily_challenge_play.dart';
import '../../screens/daily_challenge/daily_challenge_result_screen.dart';
import '../../screens/daily_challenge/daily_challenge_routes.dart';
import 'challenge_completed_banner.dart';
import 'challenge_current_card.dart';
import 'challenge_message_view.dart';
import 'challenge_progress_header.dart';
import 'challenge_question_tile.dart';

/// Today's questions: the progress, the "all done" banner and one card per
/// question (the current one large). Opens the question, or its result.
class ChallengeHubQuestions extends StatelessWidget {
  final DailyChallengeToday today;

  const ChallengeHubQuestions({super.key, required this.today});

  void _open(BuildContext context, DailyChallengeQuestion question) {
    final answer = question.answer;
    pushDailyChallenge(
      context,
      answer == null ? dailyChallengePlayScreen(question) : DailyChallengeResultScreen(question: question, answer: answer),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (today.questions.isEmpty) {
      return ChallengeMessageView(
        icon: Icons.wb_sunny_outlined,
        title: context.tr('Hoy no hay preguntas'),
        message: context.tr('Vuelve mañana para un nuevo reto.'),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ChallengeProgressHeader(today: today),
      const SizedBox(height: 14),
      if (today.completed) ...[
        const ChallengeCompletedBanner(),
        const SizedBox(height: 12),
      ],
      for (final question in today.questions) ...[
        if (question.isCurrent)
          ChallengeCurrentCard(question: question, onAnswer: () => _open(context, question))
        else
          ChallengeQuestionTile(question: question, onTap: () => _open(context, question)),
        const SizedBox(height: 12),
      ],
    ]);
  }
}
