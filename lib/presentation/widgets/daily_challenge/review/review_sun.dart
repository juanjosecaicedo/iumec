import 'package:material_ui/material_ui.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../play/challenge_sun.dart';

/// The sun behind the verdict. It comes up to where the answer left it
/// ([drop], as a share of its size), again each time [playId] changes.
class ReviewSun extends StatelessWidget {
  final double drop;
  final int playId;

  const ReviewSun({super.key, required this.drop, required this.playId});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(builder: (context, box) {
          final top = MediaQuery.paddingOf(context).top;
          final tall = box.maxHeight - top > 400;
          final size = tall ? 440.0 : 300.0;
          final center = tall ? box.maxHeight / 2 : top + (box.maxHeight - top) * .56;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: (box.maxWidth - size) / 2,
              top: center - size / 2 + size * drop,
              child: GameAnimated(GameMove.sunrise, playId: playId, child: ChallengeSun(size: size)),
            ),
          ]);
        }),
      );
}
