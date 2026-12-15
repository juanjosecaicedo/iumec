import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_chip.dart';
import 'onboarding_motion.dart';
import 'onboarding_pulse_rings.dart';

/// Step 1: the logo pops in with pulsing rings, and the app's main parts
/// float around it.
class OnboardingWelcomeArt extends StatelessWidget {
  const OnboardingWelcomeArt({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget chip(String text, OnboardingChipTone tone, int delayMs, double phase) => Appear(
          delay: Duration(milliseconds: delayMs),
          fromScale: 0.6,
          rise: 0,
          child: floating(OnboardingChip(context.tr(text), tone: tone), phase: phase),
        );

    return SizedBox(
      width: 340,
      height: 340,
      child: Stack(children: [
        Center(
          child: OnboardingPulseRings(
            size: 150,
            child: Appear(
              fromScale: 0.6,
              rise: 0,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.inverseSurface,
                  image: const DecorationImage(image: AssetImage('assets/logo.png'), fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
        Positioned(left: 0, top: 60, child: chip('Reto diario', OnboardingChipTone.neutral, 300, 0)),
        Positioned(right: 0, top: 100, child: chip('Tu sede', OnboardingChipTone.active, 450, 0.3)),
        Positioned(left: 20, bottom: 56, child: chip('Citas', OnboardingChipTone.neutral, 600, 0.55)),
        Positioned(right: 10, bottom: 30, child: chip('Versículo del día', OnboardingChipTone.ink, 750, 0.8)),
      ]),
    );
  }
}
