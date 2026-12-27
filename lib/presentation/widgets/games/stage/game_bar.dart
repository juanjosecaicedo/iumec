import 'package:material_ui/material_ui.dart';
import '../../daily_challenge/motion/challenge_motion.dart';

/// A rounded bar that fills up to [value] (0–1), animated.
class GameBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color track;
  final double height;

  /// The least it shows, so an empty goal still has a start.
  final double least;

  const GameBar({super.key, required this.value, required this.color, required this.track, this.height = 10, this.least = 0});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: ColoredBox(
            color: track,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value.clamp(least, 1).toDouble()),
                duration: ChallengeMotion.of(context, const Duration(milliseconds: 700)),
                curve: const Cubic(.3, .8, .3, 1),
                builder: (context, v, child) => FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: v, child: child),
                child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99))),
              ),
            ),
          ),
        ),
      );
}
