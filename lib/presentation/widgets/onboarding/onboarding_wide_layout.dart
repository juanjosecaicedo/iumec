import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_actions.dart';
import 'onboarding_layout_props.dart';
import 'onboarding_steps.dart';
import 'onboarding_text.dart';

/// Tablets in landscape and computers: a dark panel with the illustration
/// and the list of steps (each one opens its step), and the text and
/// buttons on the right.
class OnboardingWideLayout extends StatelessWidget {
  final OnboardingLayoutProps props;
  const OnboardingWideLayout({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = cs.onInverseSurface;
    final p = props;

    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        width: 520,
        color: cs.inverseSurface,
        padding: const EdgeInsets.all(36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const CircleAvatar(radius: 20, backgroundImage: AssetImage('assets/logo.png')),
            const SizedBox(width: 12),
            Text('IUMEC', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink)),
          ]),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(32)),
                child: FittedBox(fit: BoxFit.scaleDown, child: onboardingSwitch(p.art)),
              ),
            ),
          ),
          for (var i = 0; i < onboardingSteps.length; i++)
            Material(
              color: i == p.step ? ink.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => p.onPick(i),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < p.step ? cs.inversePrimary : (i == p.step ? ink : ink.withValues(alpha: 0.3)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      context.tr(onboardingSteps[i].$1),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == p.step ? FontWeight.w600 : FontWeight.w400,
                        color: i == p.step ? ink : ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                OnboardingText(step: p.step, large: true),
                const SizedBox(height: 32),
                OnboardingActions(props: p, wide: true),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}
