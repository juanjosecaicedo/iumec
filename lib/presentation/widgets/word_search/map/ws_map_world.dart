import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../games/stage/game_bar.dart';

/// The world on screen, how much of it is done and the arrows to the others.
class WsMapWorld extends StatelessWidget {
  final WordSearchWorldSummary world;

  /// Levels finished, as the journey tells them.
  final int done;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const WsMapWorld({super.key, required this.world, required this.done, this.onPrevious, this.onNext});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    Widget arrow(VoidCallback onTap, String label, bool back) => IconButton(
          tooltip: context.tr(label),
          // Both arrows use the same glyph: chevron_left_rounded came out empty on devices.
          icon: Transform.flip(flipX: back, child: Icon(Icons.chevron_right_rounded, color: c.ink)),
          onPressed: onTap,
        );
    return Container(
      padding: EdgeInsets.fromLTRB(onPrevious == null ? 16 : 0, 12, onNext == null ? 16 : 0, 12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        if (onPrevious != null) arrow(onPrevious!, 'Mundo anterior', true),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Expanded(
                child: Text(
                  context.tr('Mundo {n} · {title}').replaceAll('{n}', '${world.order}').replaceAll('{title}', world.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GamePalette.text(17, weight: FontWeight.w700, color: c.ink),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.tr('{done} de {total}').replaceAll('{done}', '$done').replaceAll('{total}', '${world.levelsCount}'),
                style: GamePalette.text(13, color: c.muted),
              ),
            ]),
            const SizedBox(height: 8),
            GameBar(value: world.levelsCount == 0 ? 0 : done / world.levelsCount, color: GamePalette.trail, track: c.soft),
          ]),
        ),
        if (onNext != null) arrow(onNext!, 'Mundo siguiente', false),
      ]),
    );
  }
}
