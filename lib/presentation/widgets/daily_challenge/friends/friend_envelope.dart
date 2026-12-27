import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/cup_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';
import 'friend_cover.dart';

/// An envelope sealed with the cover, the name of the challenge and who
/// invites to it.
class FriendEnvelope extends StatelessWidget {
  final String cover;
  final String name;
  final String text;
  final bool wide;

  const FriendEnvelope({super.key, required this.cover, required this.name, required this.text, required this.wide});

  @override
  Widget build(BuildContext context) => GameFit(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GameAnimated(
            GameMove.jig,
            child: Stack(alignment: const Alignment(0, .25), children: [
              const GameSvg(envelopeArt, viewBox: envelopeGrid, width: 150, height: 104),
              Container(
                width: 56,
                height: 56,
                margin: const EdgeInsets.only(top: 8),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: GamePalette.streakDay, shape: BoxShape.circle),
                child: FriendCoverIcon(cover: cover, size: 32),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Text(name, textAlign: TextAlign.center, style: GamePalette.title(wide ? 36 : 28, height: 1.15, color: Colors.white)),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(text, textAlign: TextAlign.center, style: GamePalette.text(15, weight: FontWeight.w600, height: 21 / 15, color: Colors.white)),
          ),
        ]),
      );
}
