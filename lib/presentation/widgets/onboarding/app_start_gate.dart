import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/services/notification_navigation_service.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/onboarding_screen.dart';
import '../document_lookup/open_member_identification.dart';
import '../navigation_shell.dart';
import '../registration/open_registration_onboarding.dart';

/// Shows the onboarding the first time the app opens on a device, then the
/// app. The onboarding's last step can go straight to identifying or
/// registering.
class AppStartGate extends StatefulWidget {
  final bool showOnboarding;
  const AppStartGate({super.key, required this.showOnboarding});

  @override
  State<AppStartGate> createState() => _AppStartGateState();
}

class _AppStartGateState extends State<AppStartGate> {
  late bool _onboarding = widget.showOnboarding;

  final _session = sl<MemberSessionProvider>();

  Future<void> _finish(OnboardingExit exit) async {
    // The saved session may still be loading when the person taps.
    await _session.init();
    if (!mounted) return;
    setState(() => _onboarding = false);
    // Someone already signed in goes straight to the app.
    if (exit == OnboardingExit.explore || _session.isIdentified) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = sl<NotificationNavigationService>().navigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      if (exit == OnboardingExit.identify) {
        openMemberIdentification(ctx, _session);
      } else {
        openRegistrationOnboarding(ctx);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _onboarding
          ? ListenableBuilder(
              key: const ValueKey('onboarding'),
              listenable: _session,
              builder: (context, child) => OnboardingScreen(
                onFinish: _finish,
                identified: _session.isIdentified,
              ),
            )
          : const NavigationShell(key: ValueKey('app')),
    );
  }
}
