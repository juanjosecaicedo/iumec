import 'package:material_ui/material_ui.dart';
import '../../core/di/injection.dart';
import '../../core/services/onboarding_prefs.dart';
import '../../core/services/push_notification_service.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/onboarding/onboarding_compact_layout.dart';
import '../widgets/onboarding/onboarding_layout_props.dart';
import '../widgets/onboarding/onboarding_permissions_mixin.dart';
import '../widgets/onboarding/onboarding_steps.dart';
import '../widgets/onboarding/onboarding_wide_layout.dart';

export '../widgets/onboarding/onboarding_steps.dart' show OnboardingExit;

/// The six-step welcome shown once per device. The permission switches ask
/// the system as soon as they are turned on; finishing saves it as seen and,
/// if notifications were left on without touching them, asks for them then.
class OnboardingScreen extends StatefulWidget {
  final ValueChanged<OnboardingExit> onFinish;

  /// Whether the member already has a session on this device.
  final bool identified;
  const OnboardingScreen({super.key, required this.onFinish, this.identified = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with OnboardingPermissionsMixin {
  int _step = 0;
  bool _finishing = false;

  void _go(int step) => setState(() => _step = step.clamp(0, onboardingSteps.length - 1));

  Future<void> _finish(OnboardingExit exit) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await OnboardingPrefs.finish(notificationsOn: notificationsOn);
    final push = sl<PushNotificationService>();
    if (notificationsOn && !notificationsAsked) {
      push.deferPermission = false;
      await push.enableNotifications();
    } else if (!notificationsOn && notificationsAsked) {
      await push.disableNotifications();
    }
    widget.onFinish(exit);
  }

  @override
  Widget build(BuildContext context) {
    final art = onboardingArt(
      step: _step,
      notifications: notificationsOn,
      location: locationOn,
      onNotifications: toggleNotifications,
      onLocation: toggleLocation,
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final props = OnboardingLayoutProps(
            step: _step,
            art: KeyedSubtree(key: ValueKey(_step), child: art),
            busy: _finishing,
            identified: widget.identified,
            onNext: () => _go(_step + 1),
            onBack: () => _go(_step - 1),
            onSkip: () => _go(onboardingSteps.length - 1),
            onPick: _go,
            onExit: _finish,
          );
          return ChallengeBreakpoints.isWide(c.maxWidth)
              ? OnboardingWideLayout(props: props)
              : OnboardingCompactLayout(props: props);
        }),
      ),
    );
  }
}
