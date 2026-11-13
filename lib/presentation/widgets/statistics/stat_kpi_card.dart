import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'statistics_formatters.dart';

class StatKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final double? growthPercentage;
  final bool? positiveIsGood;
  final VoidCallback? onTap;

  const StatKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.iconColor = LuminaFaithDesignSystem.primary,
    this.iconBgColor = const Color(0xFFE8F5E9),
    this.growthPercentage,
    this.positiveIsGood = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasGrowth = growthPercentage != null;
    final pct = growthPercentage ?? 0.0;
    final isUp = pct >= 0;
    final isGood = positiveIsGood == true ? isUp : !isUp;
    final trendColor = pct == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (isGood ? const Color(0xFF059669) : LuminaFaithDesignSystem.error);
    final trendBg = pct == 0
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : (isGood ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2));

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: iconColor, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 10.5,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasGrowth) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: trendBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            StatisticsFormatters.formatGrowth(pct),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: trendColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            pct == 0
                                ? Icons.remove
                                : (isUp ? Icons.north_east : Icons.south_east),
                            size: 10,
                            color: trendColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
