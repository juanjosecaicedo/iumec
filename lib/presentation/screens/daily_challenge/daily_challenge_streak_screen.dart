import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/streak/streak_calendar.dart';
import '../../widgets/daily_challenge/streak/streak_milestones.dart';
import '../../widgets/daily_challenge/streak/streak_scene.dart';
import '../../widgets/daily_challenge/streak/streak_shield_card.dart';
import '../../widgets/daily_challenge/streak/streak_sky.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import '../../widgets/games/stage/game_stage_pending.dart';

/// The member's streak: days in a row over a campfire, the month, the shields
/// and the milestones.
class DailyChallengeStreakScreen extends StatefulWidget {
  const DailyChallengeStreakScreen({super.key});

  @override
  State<DailyChallengeStreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<DailyChallengeStreakScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadStreak(month: DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final streak = details.streak.value;
    if (streak == null) return GameStagePending(title: 'Tu racha', data: details.streak, onRetry: details.loadStreak);

    return Scaffold(
      body: GameStageLayout(
        color: GamePalette.night,
        height: 390,
        onRefresh: details.loadStreak,
        bar: const GameStageBar(title: 'Tu racha', actions: [GameSoundButton(color: Colors.white)]),
        backdrop: const StreakSky(),
        scene: (_) => StreakScene(streak: streak),
        panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          StreakCalendar(streak: streak, month: details.month, onMonth: (month) => details.loadStreak(month: month)),
          if (streak.freezesEnabled) ...[const SizedBox(height: 18), StreakShieldCard(streak: streak)],
          const SizedBox(height: 28),
          StreakMilestones(streak: streak),
        ]),
      ),
    );
  }
}
