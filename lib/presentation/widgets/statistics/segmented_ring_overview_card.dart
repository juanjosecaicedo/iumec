import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'statistics_formatters.dart';

class RingOverviewItem {
  final String label;
  final int count;
  final Color color;

  const RingOverviewItem({
    required this.label,
    required this.count,
    required this.color,
  });
}

class SegmentedRingOverviewCard extends StatelessWidget {
  final String title;
  final String centerLabel;
  final List<RingOverviewItem> items;
  final VoidCallback? onExpand;

  const SegmentedRingOverviewCard({
    super.key,
    required this.title,
    required this.centerLabel,
    required this.items,
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    final total = items.fold<int>(0, (sum, e) => sum + e.count);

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
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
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
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: CustomPaint(
                  painter: _SegmentedTicksRingPainter(
                    items: items,
                    total: total,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          centerLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          StatisticsFormatters.formatInt(total),
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: items.map((item) {
                    final pct = total > 0 ? (item.count / total * 100) : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF334155),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${pct.round()}% (${item.count})',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: total > 0
                                  ? (item.count / total).clamp(0.0, 1.0)
                                  : 0.0,
                              minHeight: 5,
                              backgroundColor: const Color(0xFFF1F5F9),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                item.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedTicksRingPainter extends CustomPainter {
  final List<RingOverviewItem> items;
  final int total;

  _SegmentedTicksRingPainter({required this.items, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    const tickCount = 36;
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2 - 2;
    final innerRadius = outerRadius - 14;

    final tickColors = <Color>[];
    if (total <= 0) {
      for (int i = 0; i < tickCount; i++) {
        tickColors.add(const Color(0xFFE2E8F0));
      }
    } else {
      for (final item in items) {
        final count = ((item.count / total) * tickCount).round();
        for (int i = 0; i < count && tickColors.length < tickCount; i++) {
          tickColors.add(item.color);
        }
      }
      while (tickColors.length < tickCount) {
        tickColors.add(
          items.isNotEmpty ? items.last.color : const Color(0xFFE2E8F0),
        );
      }
    }

    for (int i = 0; i < tickCount; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / tickCount);
      final p1 = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final paint = Paint()
        ..color = tickColors[i]
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedTicksRingPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.items != items;
}
