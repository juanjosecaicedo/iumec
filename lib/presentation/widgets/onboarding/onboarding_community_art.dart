import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'onboarding_chip.dart';
import 'onboarding_motion.dart';

/// Step 4: a month with an appointment and a birthday marked, and floating
/// labels for both.
class OnboardingCommunityArt extends StatelessWidget {
  const OnboardingCommunityArt({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget day(int n) {
      final (bg, fg, delay) = switch (n) {
        17 => (cs.inverseSurface, cs.onInverseSurface, 400),
        20 => (cs.primaryContainer, cs.primary, 650),
        _ => (null, cs.onSurfaceVariant, 0),
      };
      final cell = Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Text('$n', style: TextStyle(fontSize: 12, fontWeight: bg == null ? FontWeight.w400 : FontWeight.w700, color: fg)),
      );
      return bg == null ? cell : Appear(delay: Duration(milliseconds: delay), fromScale: 0.5, rise: 0, child: cell);
    }

    return SizedBox(
      width: 340,
      height: 340,
      child: Stack(alignment: Alignment.center, children: [
        Appear(
          child: Container(
            width: 270,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('Diciembre'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [for (var n = 7; n <= 27; n++) day(n)],
              ),
            ]),
          ),
        ),
        Positioned(
          right: 0,
          top: 24,
          child: Appear(
            delay: const Duration(milliseconds: 600),
            fromScale: 0.6,
            rise: 0,
            child: floating(OnboardingChip(context.tr('Cita con el pastor · 10:00 AM'), tone: OnboardingChipTone.ink)),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 28,
          child: Appear(
            delay: const Duration(milliseconds: 850),
            fromScale: 0.6,
            rise: 0,
            child: floating(OnboardingChip(context.tr('Hoy cumple Diana'), tone: OnboardingChipTone.active), phase: 0.4),
          ),
        ),
      ]),
    );
  }
}
