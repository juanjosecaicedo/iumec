import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'statistics_formatters.dart';

class CapsuleSegment {
  final String label;
  final int count;
  final Color color;

  const CapsuleSegment({
    required this.label,
    required this.count,
    required this.color,
  });
}

class CapsuleDistributionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<CapsuleSegment> segments;
  final VoidCallback? onExpand;

  const CapsuleDistributionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.segments,
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<int>(0, (sum, s) => sum + s.count);
    const totalCapsules = 28;

    // Distribute capsules proportionally
    final capsuleColors = <Color>[];
    if (total <= 0) {
      for (int i = 0; i < totalCapsules; i++) {
        capsuleColors.add(const Color(0xFFE2E8F0));
      }
    } else {
      for (final seg in segments) {
        final count = ((seg.count / total) * totalCapsules).round();
        for (
          int i = 0;
          i < count && capsuleColors.length < totalCapsules;
          i++
        ) {
          capsuleColors.add(seg.color);
        }
      }
      while (capsuleColors.length < totalCapsules) {
        capsuleColors.add(
          segments.isNotEmpty ? segments.last.color : const Color(0xFFE2E8F0),
        );
      }
    }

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
          Row(
            children: [
              Expanded(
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
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onExpand != null)
                InkWell(
                  onTap: onExpand,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.north_east, size: 15),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: segments.map((seg) {
              final pct = total > 0 ? (seg.count / total * 100).round() : 0;
              return Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$pct%',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${StatisticsFormatters.formatInt(seg.count)} reg.',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 34,
            child: Row(
              children: List.generate(totalCapsules, (index) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: capsuleColors[index],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: segments.map((seg) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: seg.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      seg.label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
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
