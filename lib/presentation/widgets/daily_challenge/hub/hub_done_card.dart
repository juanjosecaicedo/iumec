import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../games/game_feel.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_button.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_count_up.dart';
import '../play/challenge_dawn.dart';
import 'hub_day_segments.dart';

/// The day is done: the sun is up, with the points won, and the party can be
/// repeated.
class HubDoneCard extends StatefulWidget {
  final DailyChallengeToday today;

  const HubDoneCard({super.key, required this.today});

  @override
  State<HubDoneCard> createState() => _HubDoneCardState();
}

class _HubDoneCardState extends State<HubDoneCard> {
  static const _confetti = [LuminaFaithDesignSystem.flameOuter, Colors.white, ...LuminaFaithDesignSystem.optionTones];
  int _party = 0;

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final today = widget.today;
    final total = today.questions.length;
    final points = today.questions.fold(0, (sum, q) => sum + (q.answer?.pointsAwarded ?? 0));
    final summary = '${context.tr(total == 1 ? '1 de 1 pregunta' : '{n} de {n} preguntas').replaceAll('{n}', '$total')} · ${context.tr('vuelve mañana')}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ChallengeDawn(
        risen: true,
        high: 0.12,
        share: 0.95,
        maxSun: 340,
        child: Container(
          constraints: const BoxConstraints(minHeight: 320),
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            HubDaySegments(today: today),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: ChallengeConfetti(
                key: ValueKey(_party),
                delay: Duration(milliseconds: _party == 0 ? 700 : 60),
                colors: _confetti,
                child: Column(children: [
                  GameAnimated(
                    GameMove.pop,
                    child: Text(context.tr('¡Reto completado!'), textAlign: TextAlign.center, style: GamePalette.title(28, height: 34 / 28, color: dawn.ink)),
                  ),
                  const SizedBox(height: 4),
                  ChallengeCountUp(value: points, prefix: '+', style: GamePalette.title(40, height: 1.2, color: dawn.ink)),
                  const SizedBox(height: 4),
                  Text(summary, textAlign: TextAlign.center, style: GamePalette.text(15, weight: FontWeight.w600, color: dawn.ink)),
                ]),
              ),
            ),
            GameButton(
              label: context.tr('Celebrar otra vez'),
              height: 56,
              color: dawn.action,
              textColor: dawn.onAction,
              onPressed: () {
                GameFeel.victory();
                setState(() => _party++);
              },
            ),
          ]),
        ),
      ),
    );
  }
}
