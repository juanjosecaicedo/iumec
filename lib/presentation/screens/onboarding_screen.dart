import 'package:material_ui/material_ui.dart';
import '../../core/di/injection.dart';
import '../../core/services/device_location_service.dart';
import '../../core/services/onboarding_prefs.dart';
import '../../core/services/push_notification_service.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/onboarding/onboarding_compact_layout.dart';
import '../widgets/onboarding/onboarding_layout_props.dart';
import '../widgets/onboarding/onboarding_steps.dart';
import '../widgets/onboarding/onboarding_wide_layout.dart';

export '../widgets/onboarding/onboarding_steps.dart' show OnboardingExit;

/// The six-step welcome shown once per device. Finishing or skipping saves
/// it as seen; then it asks for notifications and location only if the
/// person left those switches on.
class OnboardingScreen extends StatefulWidget {
  final ValueChanged<OnboardingExit> onFinish;

  /// Whether the member already has a session on this device.
  final bool identified;
  const OnboardingScreen({super.key, required this.onFinish, this.identified = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _notifications = true;
  bool _location = false;
  bool _finishing = false;

  void _go(int step) => setState(() => _step = step.clamp(0, onboardingSteps.length - 1));

  Future<void> _finish(OnboardingExit exit) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await OnboardingPrefs.finish(notificationsOn: _notifications);
    if (_notifications) {
      sl<PushNotificationService>().deferPermission = false;
      await sl<PushNotificationService>().enableNotifications();
    }
    if (_location) await sl<DeviceLocationService>().request();
    widget.onFinish(exit);
  }

  @override
  Widget build(BuildContext context) {
    final art = onboardingArt(
      step: _step,
      notifications: _notifications,
      location: _location,
      onNotifications: (v) => setState(() => _notifications = v),
      onLocation: (v) => setState(() => _location = v),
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
