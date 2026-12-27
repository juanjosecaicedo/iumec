import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_stars_reveal.dart';

/// Stars earned and what they mean.
class WsResultHeader extends StatelessWidget {
  final WordSearchPuzzle puzzle;
  final WordSearchLevelResult result;

  const WsResultHeader({super.key, required this.puzzle, required this.result});

  @override
  Widget build(BuildContext context) {
    final muted = LuminaFaithDesignSystem.wordSky(context).muted;
    final note = switch (result.stars) {
      3 => 'Sin pistas y dentro del tiempo',
      2 => 'Muy bien. Sin pistas y más rápido ganas 3 estrellas',
      _ => 'Nivel superado. Repítelo para ganar más estrellas',
    };
    return Column(
      children: [
        WsStarsReveal(earned: result.stars),
        const SizedBox(height: 8),
        Text(
          context.tr('¡Nivel {n} completado!').replaceAll('{n}', '${puzzle.number}'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(context.tr(note), textAlign: TextAlign.center, style: TextStyle(color: muted)),
        if (!result.improved && result.bestStars > result.stars) ...[
          const SizedBox(height: 4),
          Text(
            context.tr('Tu mejor resultado sigue siendo {n} estrellas').replaceAll('{n}', '${result.bestStars}'),
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ],
      ],
    );
  }
}
