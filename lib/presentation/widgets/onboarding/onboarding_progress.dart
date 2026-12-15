import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_steps.dart';

/// Six short bars, filled in ink up to the current step.
class OnboardingProgress extends StatelessWidget {
  final int step;
  const OnboardingProgress({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = onboardingSteps.length;
    return Semantics(
      label: '${context.tr('Paso')} ${step + 1} ${context.tr('de')} $total',
      excludeSemantics: true,
      child: Row(children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? cs.onSurface : cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
