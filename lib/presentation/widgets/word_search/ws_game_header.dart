import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_clock_text.dart';

/// Level number, theme and difficulty, and the clock.
class WsGameHeader extends StatelessWidget {
  final WordSearchPuzzle puzzle;
  final Duration Function() elapsed;
  final bool running;

  const WsGameHeader({super.key, required this.puzzle, required this.elapsed, required this.running});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = [puzzle.worldTitle ?? puzzle.title, context.tr(wsDifficultyLabel(puzzle.difficulty))].join(' · ');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Nivel {n}').replaceAll('{n}', '${puzzle.number}'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              Text(subtitle, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 16, color: cs.onSurface),
              const SizedBox(width: 6),
              WsClockText(elapsed: elapsed, running: running),
            ],
          ),
        ),
      ],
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
