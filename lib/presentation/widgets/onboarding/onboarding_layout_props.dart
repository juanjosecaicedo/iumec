import 'package:material_ui/material_ui.dart';
import 'onboarding_steps.dart';

/// What both onboarding layouts need: the step, its illustration and the
/// actions.
class OnboardingLayoutProps {
  final int step;
  final Widget art;
  final bool busy;

  /// The member already has a session, so the last step only lets them in.
  final bool identified;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final ValueChanged<int> onPick;
  final ValueChanged<OnboardingExit> onExit;

  const OnboardingLayoutProps({
    required this.step,
    required this.art,
    required this.busy,
    this.identified = false,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
    required this.onPick,
    required this.onExit,
  });

  bool get isLast => step == onboardingSteps.length - 1;
}

/// Fades and slides the new step in from the side.
Widget onboardingSwitch(Widget child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(a),
          child: child,
        ),
      ),
      child: child,
    );
