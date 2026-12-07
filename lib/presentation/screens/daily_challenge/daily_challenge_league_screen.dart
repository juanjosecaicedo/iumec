import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_division_ladder.dart';
import '../../widgets/daily_challenge/game/challenge_league_table.dart';
import 'daily_challenge_league_result_screen.dart';
import 'daily_challenge_routes.dart';

/// The member's weekly league: the division ladder and their group's table.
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

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final previous = details.league.value?.previous;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Liga semanal')),
        actions: [
          if (previous != null)
            TextButton(
              onPressed: () => pushDailyChallenge(context, DailyChallengeLeagueResultScreen(outcome: previous)),
              child: Text(context.tr('Semana pasada')),
            ),
        ],
      ),
      body: ChallengeAsyncBody(
        data: details.league,
        onRefresh: details.loadLeague,
        builder: (league) => [
          ChallengeDivisionLadder(divisions: league.divisions, current: league.division),
          const SizedBox(height: 18),
          Text(
            context.tr('Liga {name}').replaceAll('{name}', league.divisionName),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(
            league.joined
                ? context.tr('Los {n} primeros suben de división. La liga cierra el domingo a la medianoche.').replaceAll('{n}', '${league.promote}')
                : context.tr('Responde el reto de hoy para entrar a tu liga de esta semana.'),
            style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (league.joined) ChallengeLeagueTable(league: league),
          const SizedBox(height: 16),
          Text(
            context.tr('Compites con miembros de tu división. Cuentan los puntos que ganas de lunes a domingo, misiones incluidas.'),
            style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
