import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'onboarding_actions.dart';
import 'onboarding_layout_props.dart';
import 'onboarding_progress.dart';
import 'onboarding_text.dart';

/// Phones and tablets in portrait: progress and "Omitir" on top, the
/// illustration (scaled to fit the height), the text, and the buttons.
/// Swiping sideways moves between steps.
class OnboardingCompactLayout extends StatelessWidget {
  final OnboardingLayoutProps props;
  const OnboardingCompactLayout({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final p = props;
    return ChallengeReadable(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -250 && !p.isLast) p.onNext();
          if (v > 250 && p.step > 0) p.onBack();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 48,
              child: Row(children: [
                Expanded(child: OnboardingProgress(step: p.step)),
                if (!p.isLast) ...[
                  const SizedBox(width: 12),
                  TextButton(onPressed: p.onSkip, child: Text(context.tr('Omitir'))),
                ],
              ]),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: onboardingSwitch(p.art),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OnboardingText(step: p.step),
            const SizedBox(height: 24),
            OnboardingActions(props: p),
          ]),
        ),
      ),
    );
  }
}
