import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_action_card.dart';
import '../../../widgets/daily_challenge/competition/competition_banner.dart';
import '../../../widgets/daily_challenge/competition/competition_facts.dart';
import '../../../widgets/daily_challenge/competition/competition_how_to_win.dart';
import '../../../widgets/daily_challenge/competition/competition_stage_list.dart';
import '../../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../daily_challenge_routes.dart';
import 'daily_challenge_competition_apply_screen.dart';
import 'daily_challenge_competition_elected_screen.dart';
import 'daily_challenge_competition_round_screen.dart';
import 'daily_challenge_competition_standings_screen.dart';
import 'daily_challenge_competition_vote_screen.dart';

/// A competition between cells or churches: its image, stages and what the
/// member can do now (apply, vote, answer the round or follow the standings).
class DailyChallengeCompetitionScreen extends StatefulWidget {
  final int competitionId;

  const DailyChallengeCompetitionScreen({super.key, required this.competitionId});

  @override
  State<DailyChallengeCompetitionScreen> createState() => _CompetitionScreenState();
}

class _CompetitionScreenState extends State<DailyChallengeCompetitionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => context.read<DailyChallengeCompetitionProvider>().load(widget.competitionId);

  Future<void> _open(Widget screen) async {
    await pushDailyChallenge(context, screen);
    if (mounted) await context.read<DailyChallengeCompetitionProvider>().load(widget.competitionId, silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeCompetitionProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Competencia'))),
      body: ChallengeAsyncBody(
        data: provider.detail,
        onRefresh: _load,
        builder: (d) => [
          CompetitionBanner(competition: d.competition),
          const SizedBox(height: 14),
          CompetitionFacts(detail: d),
          if (d.description != null && d.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(d.description!, style: const TextStyle(fontSize: 15, height: 1.45)),
          ],
          const SizedBox(height: 20),
          CompetitionStageList(detail: d),
          const SizedBox(height: 6),
          CompetitionActionCard(
            detail: d,
            onApply: () => _open(const DailyChallengeCompetitionApplyScreen()),
            onVote: () => _open(const DailyChallengeCompetitionVoteScreen()),
            onElected: () => _open(const DailyChallengeCompetitionElectedScreen()),
            onRound: () => _open(const DailyChallengeCompetitionRoundScreen()),
            onStandings: () => _open(const DailyChallengeCompetitionStandingsScreen()),
          ),
          const SizedBox(height: 12),
          CompetitionHowToWin(detail: d, onStandings: () => _open(const DailyChallengeCompetitionStandingsScreen())),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
