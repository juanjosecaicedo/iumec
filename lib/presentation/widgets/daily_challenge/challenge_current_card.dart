import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../games/game_feel.dart';
import 'challenge_labels.dart';
import 'motion/challenge_pulse.dart';
import 'play/challenge_dawn.dart';

/// The open question of the day over its sunrise, with a big play button.
class ChallengeCurrentCard extends StatelessWidget {
  final DailyChallengeQuestion question;
  final VoidCallback onAnswer;

  const ChallengeCurrentCard({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  void _play() {
    GameFeel.play(GameSound.tap);
    onAnswer();
  }

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final overline = question.total > 1
        ? ChallengeLabels.questionOf(context, question.number, question.total)
        : context.tr('Pregunta de hoy');
    final level = ChallengeLabels.difficultyWithPoints(context, question.difficulty, question.points);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ChallengeDawn(
        low: 0.4,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 280),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$overline · $level', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: dawn.muted)),
                  const SizedBox(height: 8),
                  Text(question.title, style: TextStyle(fontSize: 23, height: 1.25, fontWeight: FontWeight.w800, color: dawn.ink)),
                  const SizedBox(height: 56),
                ]),
                ChallengePulse(
                  child: FilledButton.icon(
                    onPressed: _play,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      backgroundColor: dawn.action,
                      foregroundColor: dawn.onAction,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: Text(context.tr('Jugar ahora')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
