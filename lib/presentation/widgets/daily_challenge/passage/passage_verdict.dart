import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_count_up.dart';

/// How the passage went: the words that were right, the points and the words
/// that should have been.
class PassageVerdict extends StatelessWidget {
  final DailyChallengeAnswer answer;
  final int perfectBonus;

  const PassageVerdict({super.key, required this.answer, required this.perfectBonus});

  String _detail(BuildContext context, DailyChallengePassageAnswer p) {
    if (answer.isPractice) return context.tr('Práctica: esta respuesta no suma puntos.');
    if (p.perfect) {
      return perfectBonus > 0
          ? context.tr('Incluye {n} puntos extra por no fallar ninguna.').replaceAll('{n}', '$perfectBonus')
          : context.tr('No fallaste ninguna palabra.');
    }
    final missed = [
      for (final (i, word) in p.expected.indexed)
        if (i < p.results.length && !p.results[i])
          context.tr('«{word}» y no «{given}»').replaceAll('{word}', word).replaceAll('{given}', p.given.elementAtOrNull(i) ?? '—'),
    ];
    return '${context.tr('Era {words}').replaceAll('{words}', missed.join(', '))}.';
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final p = answer.passage;
    if (p == null) return const SizedBox.shrink();
    final title = p.perfect
        ? context.tr('¡Pasaje perfecto!')
        : context.tr('{n} de {total} palabras correctas').replaceAll('{n}', '${p.correctBlanks}').replaceAll('{total}', '${p.totalBlanks}');

    return GameAnimated(
      GameMove.up,
      child: ChallengeConfetti(
        play: p.perfect,
        colors: LuminaFaithDesignSystem.wordTones,
        child: Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: p.correctBlanks * 2 > p.totalBlanks ? c.rightSoft : c.wrongSoft, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(title, style: GamePalette.title(20, color: c.ink))),
                if (!answer.isPractice) ChallengeCountUp(value: answer.pointsAwarded, prefix: '+', style: GamePalette.text(22, weight: FontWeight.w800, color: c.ink)),
              ]),
              const SizedBox(height: 4),
              Text(_detail(context, p), style: GamePalette.text(14, height: 20 / 14, color: c.ink)),
            ]),
          ),
        ),
      ),
    );
  }
}
