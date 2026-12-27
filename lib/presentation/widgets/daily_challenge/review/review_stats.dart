import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../ranking/rank_row.dart';
import '../play/challenge_flame.dart';

/// The member's streak and points today, in the colors they have in the hub.
class ReviewStats extends StatelessWidget {
  final DailyChallengeStats stats;
  final bool showRank;

  const ReviewStats({super.key, required this.stats, required this.showRank});

  @override
  Widget build(BuildContext context) {
    final streak = stats.currentStreak;
    final rank = showRank ? stats.monthRank : null;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Tile(
          color: GamePalette.night,
          icon: ChallengeFlame(size: 21, lit: streak > 0),
          label: context.tr('Racha'),
          value: '$streak ${context.tr(streak == 1 ? 'día' : 'días')}',
          hint: streak > 0 && streak >= stats.bestStreak ? context.tr('Es tu mejor racha') : '${context.tr('Mejor racha')}: ${stats.bestStreak}',
        ),
        const SizedBox(width: 10),
        _Tile(
          color: GamePalette.purple,
          icon: const Icon(Icons.star_rounded, size: 21, color: GamePalette.star),
          label: context.tr('Mis puntos'),
          value: rankFigure(stats.totalPoints),
          hint: rank == null
              ? '${stats.correctCount} ${context.tr('aciertos')}'
              : context.tr('{rank}.º de {total} este mes').replaceAll('{rank}', '$rank').replaceAll('{total}', '${stats.monthRankedMembers ?? rank}'),
        ),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final Color color;
  final Widget icon;
  final String label;
  final String value;
  final String hint;

  const _Tile({required this.color, required this.icon, required this.label, required this.value, required this.hint});

  @override
  Widget build(BuildContext context) => Expanded(
        child: MergeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                icon,
                const SizedBox(width: 7),
                Expanded(child: Text(label, style: GamePalette.text(13, weight: FontWeight.w600, color: Colors.white))),
              ]),
              Text(value, style: GamePalette.title(24, height: 32 / 24, color: Colors.white)),
              Text(hint, style: GamePalette.text(13, height: 18 / 13, color: Colors.white)),
            ]),
          ),
        ),
      );
}
