import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_candidate_tile.dart';
import '../../../widgets/daily_challenge/competition/competition_labels.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Vote for up to [seats] candidates of the member's group, one vote each.
/// Votes can change until voting closes; counts show only after it.
class DailyChallengeCompetitionVoteScreen extends StatelessWidget {
  const DailyChallengeCompetitionVoteScreen({super.key});

  Future<void> _toggle(BuildContext context, CompetitionCandidate candidate) async {
    final provider = context.read<DailyChallengeCompetitionProvider>();
    if (!await provider.toggleVote(candidate) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<DailyChallengeCompetitionProvider>();
    final d = provider.detail.value;
    if (d == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final c = d.competition;
    final vote = d.vote;
    final open = vote?.isOpen ?? false;
    final voted = vote?.votedCandidateIds ?? const <int>[];
    final left = vote?.votesLeft ?? 0;
    final remaining = open
        ? context.tr('Te quedan {l} de {n} votos').replaceAll('{l}', '$left').replaceAll('{n}', '${c.seats}')
        : context.tr('La votación abre el {date}').replaceAll('{date}', d.votingStartOn == null ? '' : MaterialLocalizations.of(context).formatMediumDate(d.votingStartOn!));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Votación'))),
      body: ChallengeReadable(child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
        Text('${c.name} · ${d.myUnit.name}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
        Text(context.tr('Elige a tus representantes'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: open ? cs.primaryContainer : cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Expanded(child: Text(remaining, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: open ? cs.primary : cs.onSurface))),
            if (open) Text(CompetitionLabels.closesIn(context, d.votingEndOn), style: TextStyle(fontSize: 13, color: cs.primary)),
          ]),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr('Un voto por persona. Puedes cambiar tus votos hasta que cierre la votación. Los votos de cada postulado se ven al cerrar.'),
          style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Text(CompetitionLabels.n(context, '{n} postulados', d.candidates.length), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        for (final candidate in d.candidates) ...[
          CompetitionCandidateTile(
            candidate: candidate,
            voted: voted.contains(candidate.id),
            showButton: open,
            onToggle: provider.busy || (!voted.contains(candidate.id) && left == 0) ? null : () => _toggle(context, candidate),
          ),
          const SizedBox(height: 10),
        ],
      ])),
    );
  }
}
