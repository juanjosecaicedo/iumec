import 'package:material_ui/material_ui.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../play/challenge_sun.dart';

/// The sun of the earlier days: at the lower right corner on phones, half out
/// at the bottom when the stage is tall.
class HistorySun extends StatelessWidget {
  const HistorySun({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(builder: (context, box) {
          final tall = box.maxHeight - MediaQuery.paddingOf(context).top > 400;
          final size = tall ? 560.0 : 300.0;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: tall ? (box.maxWidth - size) / 2 : null,
              right: tall ? null : -110,
              bottom: tall ? -size / 2 : -110,
              child: GameAnimated(GameMove.sunrise, child: ChallengeSun(size: size)),
            ),
          ]);
        }),
      );
}
