import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_star_text.dart';

/// The main button of the map (continue with the next level, or what is
/// missing) and the member's totals under it.
class WsContinueButton extends StatelessWidget {
  final WordSearchMap map;
  final VoidCallback onPressed;

  const WsContinueButton({super.key, required this.map, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final level = map.next;
    final cs = Theme.of(context).colorScheme;
    final totals = [
      if (map.stats.currentNumber != null) context.tr('Nivel {n}').replaceAll('{n}', '${map.stats.currentNumber}'),
      context.tr('{n} ★ de {max}').replaceAll('{n}', '${map.stats.totalStars}').replaceAll('{max}', '${map.stats.possibleStars}'),
      context.tr('{n} mundos').replaceAll('{n}', '${map.worlds.length}'),
    ];
    final label = level == null
        ? context.tr('Pronto habrá más niveles')
        : level.playable
            ? context.tr('Continuar · Nivel {n}').replaceAll('{n}', '${level.number}')
            : context.tr('Te faltan {n} ★ para el siguiente mundo').replaceAll('{n}', '${level.starsMissing}');
    return SafeArea(
      top: false,
      // Centred and at most 640 wide on tablets and computers; heightFactor keeps it as short as its content.
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  onPressed: level != null && level.playable ? onPressed : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: WsStarText(label),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                ),
                const SizedBox(height: 8),
                WsStarText(totals.join('   ·   '), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
