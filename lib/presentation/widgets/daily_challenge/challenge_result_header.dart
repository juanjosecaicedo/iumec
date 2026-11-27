import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';

/// Big check or cross with a short message about the points earned.
class ChallengeResultHeader extends StatelessWidget {
  final DailyChallengeAnswer answer;

  const ChallengeResultHeader({super.key, required this.answer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = answer.isCorrect;
    final String subtitle;
    if (answer.isPractice) {
      subtitle = context.tr('Práctica: esta respuesta no suma puntos.');
    } else if (ok) {
      subtitle = context
          .tr('Sumaste {points} puntos.')
          .replaceAll('{points}', '${answer.pointsAwarded}');
    } else {
      subtitle = context
          .tr('Sumaste {points} puntos por participar.')
          .replaceAll('{points}', '${answer.pointsAwarded}');
    }

    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ok ? cs.primaryContainer : cs.errorContainer,
            ),
            child: Icon(
              ok ? Icons.check_rounded : Icons.close_rounded,
              size: 36,
              color: ok ? cs.primary : cs.onErrorContainer,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ok ? context.tr('¡Correcto!') : context.tr('Casi lo logras'),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant),
          ),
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
