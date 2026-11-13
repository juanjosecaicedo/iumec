import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'statistics_formatters.dart';

class ConversionStageItem {
  final String label;
  final int count;
  final Color color;

  const ConversionStageItem({
    required this.label,
    required this.count,
    required this.color,
  });
}

class HorizontalConversionCard extends StatelessWidget {
  final String title;
  final String headlineLabel;
  final int headlineValue;
  final double growthPercentage;
  final List<ConversionStageItem> stages;

  const HorizontalConversionCard({
    super.key,
    required this.title,
    required this.headlineLabel,
    required this.headlineValue,
    required this.growthPercentage,
    required this.stages,
  });

  @override
  Widget build(BuildContext context) {
    final total = stages.fold<int>(0, (sum, s) => sum + s.count);
    final isUp = growthPercentage >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$headlineLabel ',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: StatisticsFormatters.formatInt(headlineValue),
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: growthPercentage == 0
                      ? Theme.of(context).colorScheme.surfaceContainerLow
                      : (isUp
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      StatisticsFormatters.formatGrowth(growthPercentage),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: growthPercentage == 0
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : (isUp
                                  ? const Color(0xFF059669)
                                  : LuminaFaithDesignSystem.error),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      growthPercentage == 0
                          ? Icons.remove
                          : (isUp ? Icons.north_east : Icons.south_east),
                      size: 11,
                      color: growthPercentage == 0
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : (isUp
                                ? const Color(0xFF059669)
                                : LuminaFaithDesignSystem.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 22,
              child: total <= 0
                  ? Container(color: const Color(0xFFE2E8F0))
                  : Row(
                      children: stages.where((s) => s.count > 0).map((stage) {
                        return Expanded(
                          flex: stage.count,
                          child: Container(
                            margin: const EdgeInsets.only(right: 2),
                            decoration: BoxDecoration(
                              color: stage.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: stages.map((stage) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: stage.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${stage.label} ${StatisticsFormatters.formatInt(stage.count)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
