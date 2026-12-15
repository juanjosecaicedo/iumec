import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'onboarding_motion.dart';
import 'onboarding_word_grid.dart';

/// Step 2: a daily challenge question answers itself (the right option turns
/// green and "+10 pts" rises), above a small word search marking words.
class OnboardingChallengeArt extends StatelessWidget {
  const OnboardingChallengeArt({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget option(String text) => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(10)),
          child: Text(text, style: TextStyle(fontSize: 14, color: cs.onSurface)),
        );

    final correct = TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.of(context).disableAnimations ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      builder: (context, t, _) {
        final on = t > 0.75;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: on ? cs.primary : cs.surfaceContainer, borderRadius: BorderRadius.circular(10)),
          child: Text(on ? '27 ✓' : '27',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: on ? cs.onPrimary : cs.onSurface)),
        );
      },
    );

    return SizedBox(
      width: 340,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Appear(
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('RETO DE HOY · 1/5'),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                Text(context.tr('¿Cuántos libros tiene el Nuevo Testamento?'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 8),
                option('24'),
                const SizedBox(height: 8),
                correct,
              ]),
            ),
            Positioned(
              right: 14,
              top: 10,
              child: Appear(
                delay: const Duration(milliseconds: 1000),
                rise: 24,
                child: Text('+10 pts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.primary)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        const Appear(delay: Duration(milliseconds: 200), child: OnboardingWordGrid()),
      ]),
    );
  }
}
