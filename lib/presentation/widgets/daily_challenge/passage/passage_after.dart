import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../challenge_explanation_card.dart';
import '../game/challenge_celebration_trigger.dart';
import '../game/challenge_rewards_list.dart';

/// Below the passage once it is checked: the explanation, what else was won
/// and, when all has been seen, the celebrations.
class PassageAfter extends StatelessWidget {
  final DailyChallengeAnswerResult result;

  const PassageAfter({super.key, required this.result});

  static const _rewards = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    final events = result.events;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16),
      ChallengeCelebrationTrigger(events: events, after: ChallengeRewardsList.settled(events, first: _rewards)),
      ChallengeExplanationCard(explanation: result.answer.explanation, reference: null),
      if (events.isNotEmpty) ...[
        const SizedBox(height: 10),
        ChallengeRewardsList(events: events, first: _rewards),
      ],
    ]);
  }
}
