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
import '../../widgets/daily_challenge/play/challenge_next_button.dart';

/// Right or wrong, the points earned, the explanation and what comes next
/// (the rewards beside it on tablets and computers).
class DailyChallengeResultScreen extends StatelessWidget {
  final DailyChallengeQuestion question;
  final DailyChallengeAnswer answer;
  final int? nextQuestionId;
  final List<ChallengeEvent> events;

  /// Just answered, not looked up later: the verdict sounds.
  final bool fresh;

  const DailyChallengeResultScreen({
    super.key,
    required this.question,
    required this.answer,
    this.nextQuestionId,
    this.events = const [],
    this.fresh = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final rankingVisible = provider.today?.settings.rankingVisible ?? false;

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
          ChallengeResultHeader(answer: answer, fresh: fresh),
          ChallengeCelebrationTrigger(events: events, after: ChallengeRewardsList.settled(events)),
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
        action: ChallengeNextButton(answer: answer, nextQuestionId: nextQuestionId),
      ),
    );
  }
}
