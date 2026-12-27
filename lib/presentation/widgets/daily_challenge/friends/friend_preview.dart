import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';
import 'friend_cover.dart';

/// The challenge as it is being made: its cover, its name and what it is.
class FriendPreview extends StatelessWidget {
  final String cover;
  final String name;
  final String detail;
  final bool wide;

  const FriendPreview({super.key, required this.cover, required this.name, required this.detail, required this.wide});

  @override
  Widget build(BuildContext context) => GameFit(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GameAnimated(GameMove.pop, playId: cover, child: FriendCoverIcon(cover: cover, size: wide ? 120 : 82, stroke: 1.8)),
          SizedBox(height: wide ? 14 : 6),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GamePalette.title(wide ? 36 : 25, height: 1.2, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(detail, textAlign: TextAlign.center, style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w600, color: Colors.white)),
        ]),
      );
}
