import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_elected_header.dart';
import '../../../widgets/daily_challenge/competition/competition_rank_tile.dart';
import '../daily_challenge_routes.dart';
import 'daily_challenge_competition_round_screen.dart';
import 'daily_challenge_competition_standings_screen.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// The elected representatives of the member's group, with their votes.
class DailyChallengeCompetitionElectedScreen extends StatelessWidget {
  const DailyChallengeCompetitionElectedScreen({super.key});

  String _others(BuildContext context, ChallengeCompetitionDetail d) {
    final rest = d.candidates.where((c) => !c.elected).map((c) => '${c.name} (${c.votesCount ?? 0})').toList();
    final voters = d.vote?.votersCount;
    return [
      if (rest.isNotEmpty) context.tr('También se postularon: {names}.').replaceAll('{names}', rest.join(', ')),
      if (voters != null) context.tr('Votaron {n} miembros.').replaceAll('{n}', '$voters'),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = context.watch<DailyChallengeCompetitionProvider>().detail.value;
    if (d == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final me = d.myCandidacy?.elected ?? false;
    final elected = d.elected..sort((a, b) => (a.electedRank ?? 99).compareTo(b.electedRank ?? 99));
    final others = _others(context, d);

    return Scaffold(
      appBar: AppBar(title: Text(d.competition.name)),
      body: ChallengeReadable(child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
        CompetitionElectedHeader(detail: d, isMe: me),
        const SizedBox(height: 22),
        Text(context.tr('Representantes de {unit}').replaceAll('{unit}', d.myUnit.name), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final c in elected)
          CompetitionRankTile(
            rank: '${c.electedRank ?? '-'}.º',
            name: c.isMe ? '${c.name} (${context.tr('tú')})' : c.name,
            value: context.tr('{n} votos').replaceAll('{n}', '${c.votesCount ?? 0}'),
            mine: c.isMe,
            avatar: true,
          ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(others, style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
        ],
        const SizedBox(height: 24),
        if (me && d.stage == CompetitionStage.active) ...[
          FilledButton(
            onPressed: () => pushDailyChallenge(context, const DailyChallengeCompetitionRoundScreen()),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(context.tr('Responder la ronda de hoy')),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: () => pushDailyChallenge(context, const DailyChallengeCompetitionStandingsScreen()),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(context.tr('Ver clasificación')),
        ),
      ])),
    );
  }
}
