import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import 'motion/challenge_confetti.dart';
import 'motion/challenge_count_up.dart';
import 'motion/challenge_motion.dart';

/// Big check or cross that pops in, a confetti burst when correct and the
/// points earned counting up.
class ChallengeResultHeader extends StatelessWidget {
  final DailyChallengeAnswer answer;

  const ChallengeResultHeader({super.key, required this.answer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = answer.isCorrect;
    final subtitleStyle = TextStyle(fontSize: 15, color: cs.onSurfaceVariant);

    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          ChallengeConfetti(
            play: ok,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: ChallengeMotion.of(context, const Duration(milliseconds: 750)),
              curve: ok ? ChallengeMotion.pop : Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(shape: BoxShape.circle, color: ok ? cs.primaryContainer : cs.errorContainer),
                child: Icon(ok ? Icons.check_rounded : Icons.close_rounded, size: 40, color: ok ? cs.primary : cs.onErrorContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ok ? context.tr('¡Correcto!') : context.tr('Casi lo logras'),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          if (answer.isPractice)
            Text(context.tr('Práctica: esta respuesta no suma puntos.'), textAlign: TextAlign.center, style: subtitleStyle)
          else ...[
            ChallengeCountUp(
              value: answer.pointsAwarded,
              prefix: '+',
              suffix: ' pts',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: ok ? cs.primary : cs.onSurface),
            ),
            Text(
              ok ? context.tr('¡Bien hecho!') : context.tr('Por participar. ¡Sigue aprendiendo!'),
              textAlign: TextAlign.center,
              style: subtitleStyle,
            ),
          ],
          if (answer.bonusPoints > 0) ...[
            const SizedBox(height: 8),
            Text(
              context
                  .tr('¡Incluye {bonus} puntos de bonus por tu racha!')
                  .replaceAll('{bonus}', '${answer.bonusPoints}'),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary),
            ),
          ],
        ],
      ),
    );
  }
}
