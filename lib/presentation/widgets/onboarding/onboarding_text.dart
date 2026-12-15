import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_layout_props.dart';
import 'onboarding_steps.dart';

/// The step's title and text, sliding in with each step. [large] for wide
/// screens, where it also shows "Paso N de 6".
class OnboardingText extends StatelessWidget {
  final int step;
  final bool large;
  const OnboardingText({super.key, required this.step, this.large = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (_, title, body) = onboardingSteps[step];
    return onboardingSwitch(
      Column(
        key: ValueKey(step),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (large) ...[
            Text(
              '${context.tr('PASO')} ${step + 1} ${context.tr('DE')} ${onboardingSteps.length}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
          ],
          Semantics(
            header: true,
            child: Text(
              context.tr(title),
              style: TextStyle(
                fontSize: large ? 44 : 28,
                height: large ? 1.15 : 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: large ? -1 : -0.5,
                color: cs.onSurface,
              ),
            ),
          ),
          SizedBox(height: large ? 14 : 10),
          Text(
            context.tr(body),
            style: TextStyle(fontSize: large ? 18 : 16, height: 1.5, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
