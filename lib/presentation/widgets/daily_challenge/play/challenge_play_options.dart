import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import 'challenge_play_controller.dart';
import 'challenge_play_option.dart';

/// The options of the question, each as the moment of the play asks.
class ChallengePlayOptions extends StatelessWidget {
  final ChallengePlayController play;

  const ChallengePlayOptions({super.key, required this.play});

  @override
  Widget build(BuildContext context) {
    const tones = LuminaFaithDesignSystem.optionTones;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, option) in play.question.options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ChallengePlayOption(
            option: option,
            tone: tones[i % tones.length],
            look: _look(option),
            onTap: play.asking ? () => play.pick(option.id) : null,
          ),
        ),
    ]);
  }

  ChallengeOptionLook _look(DailyChallengeOption option) {
    final picked = option.id == play.selected;
    if (play.asking) return picked ? ChallengeOptionLook.picked : ChallengeOptionLook.open;
    if (!play.revealed) return picked ? ChallengeOptionLook.waiting : ChallengeOptionLook.faded;
    final answer = play.result!.answer;
    if (option.id == answer.correctOptionId || (picked && answer.isCorrect)) return ChallengeOptionLook.right;
    return picked ? ChallengeOptionLook.wrong : ChallengeOptionLook.faded;
  }
}
