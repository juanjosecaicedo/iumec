import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_rank_tile.dart';

/// The representatives of the member's group, whether they answered today and their points.
class CompetitionRepresentativesList extends StatelessWidget {
  final ChallengeCompetitionDetail detail;

  const CompetitionRepresentativesList({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final reps = [...detail.representatives]..sort((a, b) => b.points.compareTo(a.points));
    final me = detail.candidates.where((c) => c.isMe).firstOrNull?.memberId;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(context.tr('Tus representantes'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      if (reps.isEmpty)
        Text(context.tr('Tu grupo no tiene representantes elegidos.'), style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      for (final (i, r) in reps.indexed)
        CompetitionRankTile(
          rank: '${i + 1}',
          name: r.memberId == me ? '${r.name} (${context.tr('tú')})' : r.name,
          subtitle: r.answeredToday ? context.tr('Respondió hoy') : context.tr('Aún no responde hoy'),
          value: '${r.points}',
          mine: r.memberId == me,
          avatar: true,
        ),
    ]);
  }
}
