import 'package:material_ui/material_ui.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_motion.dart';
import 'challenge_league_emblem.dart';

/// The emblem of the week. Going up ([up]), the old one steps aside when it
/// [started] and the new one climbs into its place; going down it comes down
/// softly; staying, it only appears.
class LeagueClimb extends StatelessWidget {
  final int from;
  final int to;
  final String result;
  final bool started;

  const LeagueClimb({super.key, required this.from, required this.to, required this.result, required this.started});

  bool get up => result == 'promoted';

  @override
  Widget build(BuildContext context) {
    if (!up) {
      return Center(
        child: GameAnimated(result == 'demoted' ? GameMove.sink : GameMove.pop, child: ChallengeLeagueEmblem(level: to, size: 195)),
      );
    }
    return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
      TweenAnimationBuilder<double>(
        tween: Tween(end: started ? 1 : 0),
        duration: ChallengeMotion.of(context, const Duration(milliseconds: 700)),
        curve: Curves.easeInOutCubic,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(-124 * t, 96 * t),
          child: Transform.scale(scale: 1 - .66 * t, child: child),
        ),
        child: ChallengeLeagueEmblem(level: from, size: 190),
      ),
      if (started) GameAnimated(GameMove.climb, delay: const Duration(milliseconds: 350), child: ChallengeLeagueEmblem(level: to, size: 220)),
    ]);
  }
}
