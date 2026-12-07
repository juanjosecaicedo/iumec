import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import 'challenge_game_card.dart';

/// Every cell of the competition with its score bar.
class ChallengeGroupStandings extends StatelessWidget {
  final List<ChallengeGroupStanding> standings;

  const ChallengeGroupStandings({super.key, required this.standings});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final top = standings.isEmpty ? 1.0 : standings.map((s) => s.score).reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Tabla de células'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        for (final row in standings)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: row.isMine ? cs.primaryContainer : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              SizedBox(width: 30, child: Text('${row.rank}.º', style: const TextStyle(fontWeight: FontWeight.w700))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(row.name, style: TextStyle(fontWeight: FontWeight.w600, color: row.isMine ? cs.primary : cs.onSurface))),
                    Text(row.score.toStringAsFixed(row.score == row.score.roundToDouble() ? 0 : 1), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 6),
                  ChallengeBar(value: top <= 0 ? 0 : row.score / top, active: row.isMine),
                  const SizedBox(height: 4),
                  Text(
                    context
                        .tr('{n} miembros · {done} respondieron hoy')
                        .replaceAll('{n}', '${row.membersCount}')
                        .replaceAll('{done}', '${row.answeredToday}'),
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ]),
              ),
            ]),
          ),
      ],
    );
  }
}
