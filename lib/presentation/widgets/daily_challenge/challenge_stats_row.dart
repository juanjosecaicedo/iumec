import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_summary.dart';
import 'motion/challenge_count_up.dart';
import 'motion/challenge_pulse.dart';

/// Streak and points side by side.
class ChallengeStatsRow extends StatelessWidget {
  final DailyChallengeStats stats;
  final bool showRank;

  const ChallengeStatsRow({super.key, required this.stats, this.showRank = true});

  @override
  Widget build(BuildContext context) {
    final rank = stats.monthRank;
    final rankLabel = showRank && rank != null
        ? context
            .tr('Puesto #{rank} de {total} este mes')
            .replaceAll('{rank}', '$rank')
            .replaceAll('{total}', '${stats.monthRankedMembers ?? rank}')
        : '${stats.correctCount} ${context.tr('aciertos')}';

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_outlined,
            label: context.tr('Racha'),
            value: stats.currentStreak,
            suffix: ' ${context.tr('días')}',
            hint: '${context.tr('Mejor racha')}: ${stats.bestStreak}',
            highlight: stats.currentStreak > 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.star_outline_rounded,
            label: context.tr('Mis puntos'),
            value: stats.totalPoints,
            hint: rankLabel,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final String suffix;
  final String hint;
  final bool highlight;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.suffix = '',
    required this.hint,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            ChallengePulse(active: highlight, child: Icon(icon, size: 18, color: highlight ? cs.primary : cs.onSurface)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          ]),
          const SizedBox(height: 6),
          ChallengeCountUp(value: value, suffix: suffix, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          Text(hint, maxLines: 2, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
