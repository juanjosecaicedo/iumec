import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import 'ws_map_stars.dart';

/// How a level stands on the trail.
enum WsNodeLook { done, next, ahead }

/// A level on the trail: its number in its own color and the stars won. The
/// one to play is larger and beats; those still ahead are pale circles.
class WsMapNode extends StatelessWidget {
  final int number;
  final WsNodeLook look;

  /// Stars in place, or null to leave them out.
  final int? stars;

  /// The pin has just arrived: it pops and sends out a ring.
  final bool fresh;
  final VoidCallback? onTap;

  const WsMapNode({super.key, required this.number, required this.look, this.stars, this.fresh = false, this.onTap});

  static double sizeOf(WsNodeLook look) => switch (look) { WsNodeLook.done => 56, WsNodeLook.next => 72, WsNodeLook.ahead => 48 };

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final size = sizeOf(look);
    final next = look == WsNodeLook.next;
    final ahead = look == WsNodeLook.ahead;
    final tone = ahead ? c.dot : LuminaFaithDesignSystem.wordTone(number);
    final won = stars;

    final circle = Material(
      color: tone,
      shape: CircleBorder(side: BorderSide(color: c.card, width: next ? 5 : 4)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: ahead
                ? null
                : Text('$number', textScaler: TextScaler.noScaling, style: GamePalette.text(next ? 24 : 19, weight: FontWeight.w800, color: Colors.white)),
          ),
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      onTap: onTap,
      label: [
        context.tr('Nivel {n}').replaceAll('{n}', '$number'),
        if (won != null) context.tr('{n} de 3 estrellas').replaceAll('{n}', '$won'),
        if (ahead) context.tr('Bloqueado'),
      ].join(', '),
      excludeSemantics: true,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: size,
          child: Stack(clipBehavior: Clip.none, children: [
            if (fresh)
              Positioned.fill(
                child: GameAnimated(GameMove.ping, child: DecoratedBox(decoration: BoxDecoration(color: tone, shape: BoxShape.circle))),
              ),
            GameAnimated(fresh ? GameMove.pop : GameMove.beat, play: fresh || next, child: circle),
          ]),
        ),
        if (won != null) ...[const SizedBox(height: 3), WsMapStars(won: won, large: next)],
      ]),
    );
  }
}
