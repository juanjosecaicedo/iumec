import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_card.dart';

/// The world on screen: its order and levels, progress, and arrows to the others.
class WsWorldCard extends StatelessWidget {
  final WordSearchWorldSummary world;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const WsWorldCard({super.key, required this.world, this.onPrevious, this.onNext});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = context
        .tr('MUNDO {n} · NIVELES {from}–{to}')
        .replaceAll('{n}', '${world.order}')
        .replaceAll('{from}', '${world.firstNumber}')
        .replaceAll('{to}', '${world.lastNumber}');
    final progress = world.levelsCount == 0 ? 0.0 : world.completedCount / world.levelsCount;
    return WsCard(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
      child: Row(
        children: [
          IconButton(onPressed: onPrevious, icon: const Icon(Icons.chevron_left_rounded), tooltip: context.tr('Mundo anterior')),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(world.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    color: cs.primary,
                    backgroundColor: cs.surfaceContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context
                      .tr('{done} de {total} · {stars} ★')
                      .replaceAll('{done}', '${world.completedCount}')
                      .replaceAll('{total}', '${world.levelsCount}')
                      .replaceAll('{stars}', '${world.stars}'),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right_rounded), tooltip: context.tr('Mundo siguiente')),
        ],
      ),
    );
  }
}
