import 'package:material_ui/material_ui.dart';

/// How a floating label in the illustrations is painted.
enum OnboardingChipTone { neutral, active, ink }

/// A small floating label used across the onboarding illustrations.
class OnboardingChip extends StatelessWidget {
  final String text;
  final OnboardingChipTone tone;

  const OnboardingChip(this.text, {super.key, this.tone = OnboardingChipTone.neutral});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      OnboardingChipTone.neutral => (cs.surfaceContainer, cs.onSurface),
      OnboardingChipTone.active => (cs.primaryContainer, cs.primary),
      OnboardingChipTone.ink => (cs.inverseSurface, cs.onInverseSurface),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}
