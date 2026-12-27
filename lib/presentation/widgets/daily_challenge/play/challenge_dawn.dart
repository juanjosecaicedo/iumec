import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../motion/challenge_motion.dart';
import 'challenge_sun.dart';

/// The sunrise behind a question: the sun waits at the bottom edge and climbs
/// when the answer is right ([risen]). [low] and [high] say how much of the
/// sun is hidden below the edge in each place.
class ChallengeDawn extends StatelessWidget {
  final Widget child;
  final bool risen;
  final double low;
  final double high;

  /// The largest the sun gets, on tablets and computers.
  final double maxSun;

  /// Between [low] and [high], for a sun that climbs little by little; when
  /// given, it wins over [risen].
  final double? climb;

  /// Share of the width the sun takes, up to [maxSun].
  final double share;

  const ChallengeDawn({
    super.key,
    required this.child,
    this.risen = false,
    this.low = 0.62,
    this.high = 0.44,
    this.maxSun = 300,
    this.climb,
    this.share = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LuminaFaithDesignSystem.dawn(context).sky,
      child: ClipRect(
        child: Stack(children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: LayoutBuilder(builder: (context, box) {
                final size = math.min(box.maxWidth * share, maxSun);
                return TweenAnimationBuilder<double>(
                  tween: Tween(end: low + (high - low) * (climb ?? (risen ? 1 : 0))),
                  duration: ChallengeMotion.of(context, ChallengeMotion.slow),
                  curve: Curves.easeOutBack,
                  child: ChallengeSun(size: size),
                  builder: (context, hidden, child) => Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: (box.maxWidth - size) / 2, bottom: -size * hidden, child: child!),
                  ]),
                );
              }),
            ),
          ),
          child,
        ]),
      ),
    );
  }
}
