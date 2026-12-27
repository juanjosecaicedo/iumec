import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../../providers/daily_challenge_game_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_celebration_screen.dart';

/// Invisible: hands the answer's events to the game and shows the queued
/// celebrations one after another once the result is on screen.
class ChallengeCelebrationTrigger extends StatefulWidget {
  final List<ChallengeEvent> events;


  /// How long the result stays alone on screen, rewards included.
  final Duration after;

  const ChallengeCelebrationTrigger({super.key, required this.events, required this.after});

  @override
  State<ChallengeCelebrationTrigger> createState() => _CelebrationTriggerState();
}

class _CelebrationTriggerState extends State<ChallengeCelebrationTrigger> {
  @override
  void initState() {
    super.initState();
    if (widget.events.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final game = context.read<DailyChallengeGameProvider>()..addEvents(widget.events);
      // Let the result and its rewards settle in before the first celebration.
      await Future<void>.delayed(widget.after);
      while (true) {
        final event = game.takeCelebration();
        if (event == null || !mounted) return;
        await DailyChallengeCelebrationScreen.show(context, event);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
