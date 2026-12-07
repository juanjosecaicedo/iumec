import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_chest_card.dart';
import '../../widgets/daily_challenge/game/challenge_game_card.dart';
import '../../widgets/daily_challenge/game/challenge_mission_tile.dart';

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

  List<Widget> _section(BuildContext context, String title, List<ChallengeMission> missions) => [
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        for (final mission in missions) ...[
          const SizedBox(height: 10),
          ChallengeGameCard(highlighted: mission.completed, child: ChallengeMissionTile(mission: mission)),
        ],
      ];

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Misiones'))),
      body: ChallengeAsyncBody(
        data: details.missions,
        onRefresh: details.loadMissions,
        builder: (missions) => [
          if (missions.daily.isNotEmpty) ChallengeChestCard(missions: missions),
          if (missions.daily.isNotEmpty) ..._section(context, context.tr('Hoy'), missions.daily),
          if (missions.weekly.isNotEmpty) ..._section(context, context.tr('Misión de la semana'), missions.weekly),
          if (missions.daily.isEmpty && missions.weekly.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(context.tr('Hoy no hay misiones.'), textAlign: TextAlign.center),
            ),
          const SizedBox(height: 20),
          Text(
            context.tr('Los puntos de las misiones suman a tu liga y al ranking. Las misiones se renuevan cada día y cada semana.'),
            style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
