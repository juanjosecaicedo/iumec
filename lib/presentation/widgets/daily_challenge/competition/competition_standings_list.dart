import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_rank_tile.dart';

/// The top groups (all of them after "Ver todas"), the member's one tinted.
class CompetitionStandingsList extends StatefulWidget {
  final ChallengeCompetitionDetail detail;

  const CompetitionStandingsList({super.key, required this.detail});

  @override
  State<CompetitionStandingsList> createState() => _StandingsListState();
}

class _StandingsListState extends State<CompetitionStandingsList> {
  static const _top = 8;
  bool _all = false;

  String _today(BuildContext context, CompetitionStanding s) {
    final reps = s.representativesCount;
    final of = reps ?? s.membersCount;
    return context.tr('{a} de {n} respondieron hoy').replaceAll('{a}', '${s.answeredToday}').replaceAll('{n}', '$of');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = widget.detail;
    final rows = d.standings;
    final mine = rows.where((s) => s.isMine).firstOrNull;
    final shown = _all ? rows : [...rows.take(_top), if (mine != null && mine.rank > _top) mine];
    final unit = d.competition.betweenChurches ? context.tr('Iglesia') : context.tr('Célula');
    final score = d.competition.hasRepresentatives ? context.tr('Promedio') : context.tr('Puntaje');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          Expanded(child: Text(unit, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant))),
          Text(score, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
        ]),
      ),
      const SizedBox(height: 4),
      for (final s in shown)
        CompetitionRankTile(
          rank: '${s.rank}',
          name: s.name,
          subtitle: _today(context, s),
          value: s.score == s.score.roundToDouble() ? s.score.toStringAsFixed(0) : s.score.toStringAsFixed(1),
          mine: s.isMine,
        ),
      if (!_all && rows.length > _top)
        TextButton(
          onPressed: () => setState(() => _all = true),
          child: Text(context.tr(d.competition.betweenChurches ? 'Ver las {n} iglesias' : 'Ver las {n} células').replaceAll('{n}', '${rows.length}')),
        ),
    ]);
  }
}
