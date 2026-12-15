import 'package:material_ui/material_ui.dart';
import 'onboarding_motion.dart';

/// Two green rings that grow and fade from behind [child], one after the other.
class OnboardingPulseRings extends StatelessWidget {
  final double size;
  final Widget child;

  const OnboardingPulseRings({super.key, required this.size, required this.child});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    Widget ring(double t) => Transform.scale(
          scale: 0.8 + t,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: (1 - t) * 0.5), width: 2),
            ),
          ),
        );

    return Stack(alignment: Alignment.center, children: [
      Looping(
        period: const Duration(milliseconds: 2400),
        still: 1,
        builder: (context, t) => Stack(alignment: Alignment.center, children: [ring(t), ring((t + 0.5) % 1)]),
      ),
      child,
    ]);
  }
}
