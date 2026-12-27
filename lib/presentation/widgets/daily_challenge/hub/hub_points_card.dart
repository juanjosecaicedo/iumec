import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../ranking/rank_row.dart';
import 'hub_card.dart';
import 'hub_laurel.dart';

/// All the points of the member and their place this month inside a laurel;
/// it opens the ranking when the church shows it.
class HubPointsCard extends StatelessWidget {
  final DailyChallengeStats stats;
  final VoidCallback? onRanking;

  const HubPointsCard({super.key, required this.stats, this.onRanking});

  @override
  Widget build(BuildContext context) {
    final rank = onRanking == null ? null : stats.monthRank;
    final hint = rank == null
        ? '${stats.correctCount} ${context.tr('aciertos')}'
        : context
            .tr('Puesto {rank} de {total} este mes')
            .replaceAll('{rank}', '$rank')
            .replaceAll('{total}', '${stats.monthRankedMembers ?? rank}');
    return HubCard(
      color: GamePalette.purple,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onRanking,
      child: Row(children: [
        HubLaurel(
          child: rank == null
              ? const Icon(Icons.star_rounded, size: 26, color: Colors.white)
              : Text('$rank', textScaler: TextScaler.noScaling, style: GamePalette.text(rank > 99 ? 14 : 21, weight: FontWeight.w800, color: Colors.white)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${rankFigure(stats.totalPoints)} ${context.tr('puntos')}', style: GamePalette.title(22, color: Colors.white)),
            Text(hint, style: GamePalette.text(13, color: Colors.white)),
          ]),
        ),
        if (onRanking != null) const Icon(Icons.chevron_right_rounded, size: 24, color: Colors.white),
      ]),
    );
  }
}
