import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_motion.dart';

/// A blank of the passage. It takes the color of the word that lands in it;
/// checked, it shows the right word and jumps in green or shakes in red.
class PassageBlank extends StatelessWidget {
  final int number;
  final String? word;
  final Color? tone;
  final bool isNext;
  final bool? right;
  final double fontSize;
  final VoidCallback? onClear;

  const PassageBlank({super.key, required this.number, required this.word, required this.tone, required this.isNext, required this.right, required this.fontSize, this.onClear});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final w = word;
    final verdict = right;
    final fill = verdict != null ? (verdict ? c.right : c.wrong) : (w == null ? c.soft : tone ?? c.muted);
    final label = verdict != null
        ? '$w. ${context.tr(verdict ? 'Acertaste' : 'Fallaste')}'
        : w == null
            ? context.tr('Espacio {n} vacío').replaceAll('{n}', '${number + 1}')
            : context.tr('Espacio {n}: {word}. Toca para quitarla').replaceAll('{n}', '${number + 1}').replaceAll('{word}', w);

    return Semantics(
      button: onClear != null && w != null,
      onTap: w == null ? null : onClear,
      label: label,
      excludeSemantics: true,
      child: GameAnimated(
        verdict == null ? GameMove.chip : (verdict ? GameMove.hop : GameMove.shake),
        play: verdict != null || w != null,
        playId: (w, verdict),
        child: AnimatedContainer(
          duration: ChallengeMotion.of(context, const Duration(milliseconds: 150)),
          constraints: const BoxConstraints(minWidth: 78, minHeight: 40),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: isNext ? Border.all(color: GamePalette.star, width: 3) : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: w == null ? null : onClear,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(w ?? '', style: GamePalette.text(fontSize, weight: FontWeight.w800, color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
