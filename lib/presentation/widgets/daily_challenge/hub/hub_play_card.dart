import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../games/game_feel.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_button.dart';
import '../challenge_labels.dart';
import '../play/challenge_dawn.dart';
import 'hub_day_segments.dart';

/// The question to answer now over its sunrise, with a big play button.
class HubPlayCard extends StatelessWidget {
  final DailyChallengeToday today;
  final DailyChallengeQuestion question;
  final VoidCallback onPlay;

  const HubPlayCard({super.key, required this.today, required this.question, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final q = question;
    final kicker = [
      q.total > 1 ? ChallengeLabels.questionOf(context, q.number, q.total) : context.tr('Pregunta de hoy'),
      ChallengeLabels.difficultyWithPoints(context, q.difficulty, q.points),
    ].join(' · ');

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ChallengeDawn(
        // 190 of the 340 px of the sun wait below the edge.
        low: 0.56,
        share: 0.95,
        maxSun: 340,
        child: Container(
          constraints: const BoxConstraints(minHeight: 330),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                HubDaySegments(today: today),
                const SizedBox(height: 14),
                Text(kicker, style: GamePalette.text(13, weight: FontWeight.w700, color: dawn.muted)),
                const SizedBox(height: 6),
                Semantics(header: true, child: Text(q.title, style: GamePalette.title(25, height: 1.25, color: dawn.ink))),
                const SizedBox(height: 40),
              ]),
              GameAnimated(
                GameMove.slowBeat,
                child: GameButton(
                  label: context.tr(today.answeredCount == 0 ? 'Jugar ahora' : 'Seguir jugando'),
                  icon: Icons.play_arrow_rounded,
                  height: 62,
                  radius: 20,
                  fontSize: 19,
                  weight: FontWeight.w800,
                  color: dawn.action,
                  textColor: dawn.onAction,
                  onPressed: () {
                    GameFeel.play(GameSound.tap);
                    onPlay();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
