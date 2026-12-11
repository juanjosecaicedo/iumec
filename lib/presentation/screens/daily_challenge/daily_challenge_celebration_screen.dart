import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/game/challenge_celebration_actions.dart';
import '../../widgets/daily_challenge/game/challenge_celebration_view.dart';

/// A celebration of a streak milestone, a badge, a spent freeze or the daily
/// chest: full screen on phones, a dialog over the module on tablets and
/// computers. Both can share the achievement.
class DailyChallengeCelebrationScreen extends StatefulWidget {
  final ChallengeEvent event;

  const DailyChallengeCelebrationScreen({super.key, required this.event});

  /// Shows [event] over everything and waits until the member closes it.
  static Future<void> show(BuildContext context, ChallengeEvent event) {
    if (ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width)) {
      HapticFeedback.mediumImpact();
      return showDialog<void>(context: context, builder: (_) => _CelebrationDialog(event: event));
    }
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        pageBuilder: (_, _, _) => DailyChallengeCelebrationScreen(event: event),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<DailyChallengeCelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<DailyChallengeCelebrationScreen> {
  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            Expanded(child: Center(child: SingleChildScrollView(child: ChallengeCelebrationView(event: widget.event)))),
            ChallengeCelebrationActions(event: widget.event),
          ],
        ),
      ),
    );
  }
}

/// The same celebration in a 480 px dialog.
class _CelebrationDialog extends StatelessWidget {
  final ChallengeEvent event;

  const _CelebrationDialog({required this.event});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ChallengeCelebrationView(event: event),
            const SizedBox(height: 28),
            ChallengeCelebrationActions(event: event),
          ]),
        ),
      ),
    );
  }
}
