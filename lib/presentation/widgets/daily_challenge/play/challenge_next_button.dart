import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_ranking_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../games/game_feel.dart';

/// After an answer: the next question, the ranking or back.
class ChallengeNextButton extends StatelessWidget {
  final DailyChallengeAnswer answer;
  final int? nextQuestionId;

  const ChallengeNextButton({super.key, required this.answer, this.nextQuestionId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final next = provider.questionById(nextQuestionId);
    final showRanking = !answer.isPractice && (provider.today?.settings.rankingVisible ?? false);

    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      onPressed: () {
        GameFeel.play(GameSound.tap);
        if (next != null) {
          replaceDailyChallenge(context, dailyChallengePlayScreen(next));
        } else if (showRanking) {
          replaceDailyChallenge(context, const DailyChallengeRankingScreen());
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Text(
        next != null
            ? '${context.tr('Siguiente pregunta')} (${next.number}/${next.total})'
            : showRanking
                ? context.tr('Ver ranking')
                : context.tr('Volver'),
      ),
    );
  }
}
