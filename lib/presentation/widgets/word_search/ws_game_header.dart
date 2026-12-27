import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../../design_system.dart';
import 'ws_clock_text.dart';

/// The app bar title of a level: its number, and its world or theme with the difficulty.
class WsGameTitle extends StatelessWidget {
  final WordSearchPuzzle puzzle;

  const WsGameTitle({super.key, required this.puzzle});

  @override
  Widget build(BuildContext context) {
    final subtitle = [puzzle.worldTitle ?? puzzle.title, context.tr(wsDifficultyLabel(puzzle.difficulty))].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr('Nivel {n}').replaceAll('{n}', '${puzzle.number}'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        Text(
          subtitle,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, color: LuminaFaithDesignSystem.wordSky(context).muted),
        ),
      ],
    );
  }
}

/// The level's clock in a pill, for the app bar actions.
class WsClockPill extends StatelessWidget {
  final Duration Function() elapsed;
  final bool running;

  const WsClockPill({super.key, required this.elapsed, required this.running});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: LuminaFaithDesignSystem.wordSky(context).card),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 16, color: cs.onSurface),
          const SizedBox(width: 6),
          WsClockText(elapsed: elapsed, running: running),
        ],
      ),
    );
  }
}

/// Spanish label (translation key) of a difficulty.
String wsDifficultyLabel(String difficulty) => switch (difficulty) {
      'medium' => 'Medio',
      'hard' => 'Difícil',
      'expert' => 'Experto',
      _ => 'Fácil',
    };
