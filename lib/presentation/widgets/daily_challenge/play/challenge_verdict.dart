import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../game/challenge_celebration_trigger.dart';
import '../game/challenge_rewards_list.dart';
import '../motion/challenge_motion.dart';
import 'challenge_verdict_card.dart';

/// The verdict and then the rewards, one by one; celebrations wait until all
/// have been seen. Scrolls itself into view when it appears.
class ChallengeVerdict extends StatefulWidget {
  final DailyChallengeAnswerResult result;

  const ChallengeVerdict({super.key, required this.result});

  @override
  State<ChallengeVerdict> createState() => _ChallengeVerdictState();
}

class _ChallengeVerdictState extends State<ChallengeVerdict> {
  /// After the points have counted up.
  static const _rewards = Duration(milliseconds: 900);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 1,
        duration: ChallengeMotion.of(context, ChallengeMotion.normal),
        curve: ChallengeMotion.enter,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.result.events;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ChallengeVerdictCard(answer: widget.result.answer),
        ChallengeCelebrationTrigger(events: events, after: ChallengeRewardsList.settled(events, first: _rewards)),
        if (events.isNotEmpty) ...[
          const SizedBox(height: 10),
          ChallengeRewardsList(events: events, first: _rewards),
        ],
      ]),
    );
  }
}
