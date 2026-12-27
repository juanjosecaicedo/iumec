import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/missions/missions_panel.dart';
import '../../widgets/daily_challenge/missions/missions_scene.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import '../../widgets/games/stage/game_stage_pending.dart';

/// Today's and this week's missions, and the daily chest.
class DailyChallengeMissionsScreen extends StatefulWidget {
  const DailyChallengeMissionsScreen({super.key});

  @override
  State<DailyChallengeMissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<DailyChallengeMissionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadMissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final missions = details.missions.value;
    if (missions == null) return GameStagePending(title: 'Misiones', data: details.missions, onRetry: details.loadMissions);

    return Scaffold(
      body: GameStageLayout(
        color: GamePalette.teal,
        height: 304,
        onRefresh: details.loadMissions,
        bar: const GameStageBar(title: 'Misiones', actions: [GameSoundButton(color: Colors.white)]),
        scene: (wide) => MissionsScene(missions: missions, wide: wide),
        panel: MissionsPanel(missions: missions),
      ),
    );
  }
}
