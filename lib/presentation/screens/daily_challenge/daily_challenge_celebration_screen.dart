import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../widgets/daily_challenge/game/challenge_celebration_view.dart';

/// A full-screen celebration of a streak milestone, a badge, a spent freeze or
/// the daily chest.
class DailyChallengeCelebrationScreen extends StatefulWidget {
  final ChallengeEvent event;

  const DailyChallengeCelebrationScreen({super.key, required this.event});

  /// Shows [event] over everything and waits until the member closes it.
  static Future<void> show(BuildContext context, ChallengeEvent event) => Navigator.of(context).push(
        PageRouteBuilder<void>(
          fullscreenDialog: true,
          pageBuilder: (_, _, _) => DailyChallengeCelebrationScreen(event: event),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
        ),
      );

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
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.tr('Continuar')),
            ),
          ],
        ),
      ),
    );
  }
}
