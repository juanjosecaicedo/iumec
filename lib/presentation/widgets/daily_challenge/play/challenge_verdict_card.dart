import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_count_up.dart';
import '../motion/challenge_fade_in.dart';

/// Under the options once answered: right or not, the points counting up, the
/// explanation and the reference. A right answer throws confetti.
class ChallengeVerdictCard extends StatelessWidget {
  final DailyChallengeAnswer answer;

  const ChallengeVerdictCard({super.key, required this.answer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = answer.isCorrect;
    final ink = ok ? cs.onPrimaryContainer : cs.onErrorContainer;
    final explanation = answer.explanation?.trim() ?? '';
    final reference = answer.reference?.trim() ?? '';
    final bonus = context.tr('¡Incluye {bonus} puntos de bonus por tu racha!').replaceAll('{bonus}', '${answer.bonusPoints}');

    return ChallengeFadeIn(
      offset: 0.2,
      child: ChallengeConfetti(
        play: ok,
        colors: const [LuminaFaithDesignSystem.flameOuter, LuminaFaithDesignSystem.starYellow, ...LuminaFaithDesignSystem.optionTones],
        child: Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: ok ? cs.primaryContainer : cs.errorContainer, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(
                    ok ? context.tr('¡Correcto!') : context.tr('Casi lo logras'),
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink),
                  ),
                ),
                if (!answer.isPractice)
                  ChallengeCountUp(value: answer.pointsAwarded, prefix: '+', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink)),
              ]),
              if (answer.isPractice) _line(context.tr('Práctica: esta respuesta no suma puntos.'), ink),
              if (answer.bonusPoints > 0) _line(bonus, ink, bold: true),
              if (explanation.isNotEmpty) _line(explanation, ink),
              if (reference.isNotEmpty) _line(reference, ink, bold: true),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _line(String text, Color color, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(text, style: TextStyle(fontSize: 15, height: 1.45, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: color)),
      );
}
