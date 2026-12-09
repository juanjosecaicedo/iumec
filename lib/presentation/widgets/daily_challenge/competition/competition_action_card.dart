import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_game_card.dart';
import 'competition_action_copy.dart';

/// What the member can do now: apply, vote, see the elected, answer the round
/// or follow the standings. Highlighted when it needs them.
class CompetitionActionCard extends StatelessWidget {
  final ChallengeCompetitionDetail detail;
  final VoidCallback onApply;
  final VoidCallback onVote;
  final VoidCallback onElected;
  final VoidCallback onRound;
  final VoidCallback onStandings;

  const CompetitionActionCard({
    super.key,
    required this.detail,
    required this.onApply,
    required this.onVote,
    required this.onElected,
    required this.onRound,
    required this.onStandings,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final copy = CompetitionActionCopy.of(context, detail);
    final action = switch (copy.action) {
      CompetitionAction.apply => onApply,
      CompetitionAction.vote => onVote,
      CompetitionAction.elected => onElected,
      CompetitionAction.round => onRound,
      CompetitionAction.standings => onStandings,
    };

    return ChallengeGameCard(
      highlighted: copy.highlighted,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (copy.kicker != null)
          Text(copy.kicker!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: copy.highlighted ? cs.primary : cs.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(copy.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(copy.body, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
        const SizedBox(height: 14),
        copy.highlighted
            ? FilledButton(onPressed: action, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)), child: Text(copy.button))
            : OutlinedButton(onPressed: action, style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)), child: Text(copy.button)),
        if (detail.stage == CompetitionStage.applications && detail.hasApplied) ...[
          const SizedBox(height: 4),
          Center(child: TextButton(onPressed: onApply, child: Text(context.tr('Ver mi postulación')))),
        ],
      ]),
    );
  }
}
