import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_league.dart';
import '../../widgets/daily_challenge/game/challenge_league_outcome_view.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Last week's league result: moved up, stayed or moved down.
class DailyChallengeLeagueResultScreen extends StatelessWidget {
  final ChallengeLeagueOutcome outcome;

  const DailyChallengeLeagueResultScreen({super.key, required this.outcome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: context.tr('Cerrar'),
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: ChallengeReadable(child: SafeArea(child: ChallengeLeagueOutcomeView(outcome: outcome))),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('Continuar')),
        ),
      ),
    );
  }
}
