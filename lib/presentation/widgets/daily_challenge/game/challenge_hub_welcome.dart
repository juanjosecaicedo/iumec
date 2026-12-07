import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../../providers/daily_challenge_game_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_celebration_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_league_result_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';

/// Invisible: the first time the hub's progress arrives, tells the member about
/// a freeze spent overnight and about last week's league result (once each).
class ChallengeHubWelcome extends StatefulWidget {
  const ChallengeHubWelcome({super.key});

  @override
  State<ChallengeHubWelcome> createState() => _HubWelcomeState();
}

class _HubWelcomeState extends State<ChallengeHubWelcome> {
  bool _done = false;

  Future<void> _welcome(DailyChallengeGameProvider game) async {
    _done = true;
    final streak = game.progress?.streak;
    if (streak != null && await game.shouldShowFreezeUsed()) {
      if (!mounted) return;
      await DailyChallengeCelebrationScreen.show(
        context,
        ChallengeEvent(type: ChallengeEvent.freezeUsed, freezes: streak.freezes),
      );
    }
    final previous = game.progress?.league.previous;
    if (previous != null && await game.shouldShowLeagueResult()) {
      if (!mounted) return;
      await pushDailyChallenge(context, DailyChallengeLeagueResultScreen(outcome: previous));
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<DailyChallengeGameProvider>();
    if (!_done && game.progress != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_done) _welcome(game);
      });
    }
    return const SizedBox.shrink();
  }
}
