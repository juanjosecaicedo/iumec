import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_league.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/league/league_hill.dart';
import '../../widgets/daily_challenge/league/league_panel.dart';
import '../../widgets/daily_challenge/league/league_scene.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import '../../widgets/games/stage/game_stage_pending.dart';
import 'daily_challenge_league_result_screen.dart';
import 'daily_challenge_routes.dart';

/// The member's weekly league, in the color of their division.
class DailyChallengeLeagueScreen extends StatefulWidget {
  const DailyChallengeLeagueScreen({super.key});

  @override
  State<DailyChallengeLeagueScreen> createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<DailyChallengeLeagueScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadLeague();
    });
  }

  Widget _lastWeek(ChallengeLeagueOutcome outcome, Color color) => TextButton(
        onPressed: () => pushDailyChallenge(context, DailyChallengeLeagueResultScreen(outcome: outcome)),
        style: TextButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          shape: const StadiumBorder(),
          textStyle: GamePalette.text(13, weight: FontWeight.w700),
        ),
        child: Text(context.tr('Semana pasada')),
      );

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final league = details.league.value;
    if (league == null) return GameStagePending(title: 'Liga semanal', data: details.league, onRetry: details.loadLeague);

    final scene = GamePalette.leagueScene(league.division);
    final previous = league.previous;
    return Scaffold(
      body: GameStageLayout(
        color: scene.sky,
        height: 330,
        fromTop: true,
        onRefresh: details.loadLeague,
        bar: GameStageBar(title: 'Liga semanal', actions: [
          if (previous != null) _lastWeek(previous, scene.hill),
          const GameSoundButton(color: Colors.white),
        ]),
        backdrop: LeagueHill(color: scene.hill),
        scene: (wide) => LeagueScene(league: league, wide: wide),
        panel: LeaguePanel(league: league),
      ),
    );
  }
}
