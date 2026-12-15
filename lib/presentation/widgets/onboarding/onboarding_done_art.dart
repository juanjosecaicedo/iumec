import 'package:material_ui/material_ui.dart';
import 'onboarding_motion.dart';
import 'onboarding_pulse_rings.dart';

/// Step 6: a green check that pops in with pulsing rings.
class OnboardingDoneArt extends StatelessWidget {
  const OnboardingDoneArt({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 300,
      height: 300,
      child: Center(
        child: OnboardingPulseRings(
          size: 120,
          child: Appear(
            fromScale: 0.6,
            rise: 0,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(36)),
              child: Icon(Icons.check_rounded, size: 64, color: cs.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
