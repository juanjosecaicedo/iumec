import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../badges/badge_medal.dart';
import '../play/challenge_flame.dart';

/// What is celebrated, large: the flame, the badge that turns or the
/// shield.
class CelebrationPicture extends StatelessWidget {
  final ChallengeEvent event;

  const CelebrationPicture({super.key, required this.event});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 260,
        child: Center(
          child: switch (event.type) {
            ChallengeEvent.milestone => const GameAnimated(GameMove.pop, child: ChallengeFlame(size: 233)),
            ChallengeEvent.badgeEarned => GameAnimated(
                GameMove.flip,
                child: Container(
                  width: 250,
                  height: 250,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: BadgeMedal(badge: event.badge, width: 184),
                ),
              ),
            _ => const GameAnimated(GameMove.pop, child: GameSvg(shieldArt, viewBox: shieldGrid, width: 190, height: 219)),
          },
        ),
      );
}
