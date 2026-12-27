import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';

/// The three stars of a level under its circle; in the one just played they
/// spin into place.
class WsMapStars extends StatelessWidget {
  final int won;
  final bool large;

  const WsMapStars({super.key, required this.won, required this.large});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 8 : 6, vertical: large ? 3 : 2),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++)
          GameAnimated(
            GameMove.star,
            play: large && i < won,
            child: Icon(Icons.star_rounded, size: large ? 19 : 15, color: i < won ? GamePalette.star : c.dot),
          ),
      ]),
    );
  }
}
