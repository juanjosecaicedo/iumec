import 'package:material_ui/material_ui.dart';

/// Timing for the daily challenge animations. Calm and slightly slow on
/// purpose, and off entirely when the system asks for reduced motion.
class ChallengeMotion {
  const ChallengeMotion._();

  static const Curve enter = Curves.easeOutCubic;
  static const Curve pop = Curves.elasticOut;
  static const Curve change = Curves.easeInOut;

  static const Duration quick = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 900);

  /// Time between consecutive items of a staggered list.
  static const Duration stagger = Duration(milliseconds: 70);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// Where a step of a choreography is (0 → 1) when the whole animation is at
  /// [t]: the step runs from [begin] to [end] of the timeline, with [curve].
  static double phase(double t, double begin, double end, [Curve curve = Curves.linear]) =>
      curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));
}
