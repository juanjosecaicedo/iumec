import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_split_layout.dart';
import '../../widgets/daily_challenge/challenge_answer_summary.dart';
import '../../widgets/daily_challenge/challenge_explanation_card.dart';
import '../../widgets/daily_challenge/challenge_result_header.dart';
import '../../widgets/daily_challenge/challenge_stats_row.dart';
import '../../widgets/daily_challenge/game/challenge_celebration_trigger.dart';
import '../../widgets/daily_challenge/game/challenge_rewards_list.dart';
import '../../widgets/daily_challenge/motion/challenge_fade_in.dart';
import '../../widgets/daily_challenge/passage/challenge_passage_result.dart';
import 'daily_challenge_play.dart';
import 'daily_challenge_ranking_screen.dart';
import 'daily_challenge_routes.dart';

/// Right or wrong, the points earned, the explanation and what comes next
/// (the rewards beside it on tablets and computers).
class DailyChallengeResultScreen extends StatelessWidget {
  final DailyChallengeQuestion question;
  final DailyChallengeAnswer answer;
  final int? nextQuestionId;
  final List<ChallengeEvent> events;

  const DailyChallengeResultScreen({
    super.key,
    required this.question,
    required this.answer,
    this.nextQuestionId,
    this.events = const [],
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final next = provider.questionById(nextQuestionId);
    final rankingVisible = provider.today?.settings.rankingVisible ?? false;
    final showRanking = !answer.isPractice && rankingVisible;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: context.tr('Cerrar'),
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: ChallengeSplitLayout(
        primary: staggered([
          ChallengeResultHeader(answer: answer),
          ChallengeCelebrationTrigger(events: events),
          const SizedBox(height: 20),
          if (answer.passage != null)
            ChallengePassageResult(answer: answer.passage!, source: question.passage?.source ?? answer.reference)
          else
            ChallengeAnswerSummary(question: question, answer: answer),
          const SizedBox(height: 14),
          ChallengeExplanationCard(explanation: answer.explanation, reference: answer.reference),
        ]),
        secondary: [
          if (!answer.isPractice) ...staggered([
            const SizedBox(height: 14),
            ChallengeStatsRow(stats: provider.stats, showRank: rankingVisible),
            const SizedBox(height: 14),
            ChallengeRewardsList(events: events),
          ]),
        ],
        action: FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          onPressed: () {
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
        ),
      ),
    );
  }
}
