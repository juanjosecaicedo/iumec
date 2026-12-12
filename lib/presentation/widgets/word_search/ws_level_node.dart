import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_stars.dart';

/// A level on the path: its number and stars; the next one is larger and green.
class WsLevelNode extends StatelessWidget {
  final WordSearchLevelNode level;
  final bool locked;
  final VoidCallback? onTap;

  const WsLevelNode({super.key, required this.level, required this.locked, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isNext = level.state == WordSearchNodeState.next;
    final done = level.state == WordSearchNodeState.completed;
    final size = isNext ? 64.0 : 50.0;
    return Semantics(
      button: onTap != null,
      label: context.tr('Nivel {n}').replaceAll('{n}', '${level.number}'),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isNext ? cs.primaryContainer : (done ? cs.surface : cs.surfaceContainer),
                border: Border.all(color: isNext ? cs.primary : (done ? cs.outline : cs.outlineVariant), width: isNext ? 3 : 1),
              ),
              // Levels not reached yet are a small dot, with their number below.
              child: locked && !done
                  ? Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: cs.onSurfaceVariant))
                  : Text(
                      '${level.number}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isNext ? cs.primary : cs.onSurface,
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            // A light pill under the label keeps it readable over the landscape.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: cs.surface.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(999)),
              child: done
                  ? WsStars(earned: level.stars)
                  : isNext && !locked
                      ? Text(context.tr('Jugar'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary))
                      : Text('${level.number}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ),
          ],
        ),
      ),
    );
  }
}
