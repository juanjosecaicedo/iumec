import 'package:material_ui/material_ui.dart';
import '../../games/art/chest_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_motion.dart';

/// How the chest is: closed, ready to be touched, shaking as it opens, open.
enum ChestState { closed, ready, opening, open }

/// The treasure chest of the missions. Its lid rises and the light and the
/// coins come out when it opens.
class ChallengeChest extends StatelessWidget {
  final ChestState state;
  final double width;

  const ChallengeChest({super.key, required this.state, required this.width});

  static const _lid = Cubic(.3, 1.7, .5, 1);

  @override
  Widget build(BuildContext context) {
    final height = width * .86;
    Widget art(List<GameShape> shapes) => GameSvg(shapes, viewBox: chestGrid, width: width, height: height);
    final grid = height / chestGrid.height;

    return ExcludeSemantics(
      child: GameAnimated(
        state == ChestState.opening ? GameMove.shake : GameMove.jig,
        play: state == ChestState.ready || state == ChestState.opening,
        child: SizedBox(
          width: width,
          height: height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: state == ChestState.open ? 1 : 0),
            duration: ChallengeMotion.of(context, const Duration(milliseconds: 450)),
            builder: (context, t, _) => Stack(clipBehavior: Clip.none, children: [
              Opacity(opacity: t, child: art(chestRays)),
              art(chestBack),
              Opacity(opacity: t, child: art(chestCoins)),
              art(chestBox),
              Transform(
                // The lid turns on its lower edge, 100 of 190 down the grid.
                origin: Offset(width / 2, 100 * grid),
                transform: Matrix4.translationValues(0, -34 * grid * _lid.transform(t), 0)
                  ..multiply(Matrix4.diagonal3Values(1, 1 - .38 * _lid.transform(t), 1)),
                child: art(chestLid),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
