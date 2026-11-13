import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
class SemiCircleGaugeCard extends StatelessWidget {
  final DonationTypesBreakdown donations;
  final String title;
  final VoidCallback? onExpand;

  const SemiCircleGaugeCard({
    super.key,
    required this.donations,
    this.title = 'Donaciones por Categoría',
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    final items = donations.tooltipData;
    final summary = donations.summary;
    final hasData = items.isNotEmpty;

    final segments = List.generate(items.length, (i) {
      final item = items[i];
      final fallback = StatisticsFormatters
          .chartPalette[i % StatisticsFormatters.chartPalette.length];
      final color = StatisticsFormatters.parseHexColor(
        item.fill,
        fallback: fallback,
      );
      return _GaugeSegment(
        label: item.category,
        percentage: item.percentage,
        amountFormatted: i < donations.legend.length
            ? donations.legend[i].amount
            : StatisticsFormatters.formatCurrency(item.amount),
        donationCount: item.donationCount,
        color: color,
      );
    });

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
                    const SizedBox(height: 2),
                    Text(
                      '${summary.totalDonations} aportes en ${summary.totalCampaigns} campañas este mes',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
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
          Center(
            child: SizedBox(
              width: 220,
              height: 122,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SemiCircleGaugePainter(segments: segments),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('Total Recaudado'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.total,
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (!hasData)
            Center(
              child: Text(
                context.tr('Sin donaciones registradas en campañas durante el mes actual.'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontSize: 11.5,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: segments.map((seg) {
                    return SizedBox(
                      width: itemWidth,
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: seg.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              seg.label,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF475569),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${seg.percentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _GaugeSegment {
  final String label;
  final double percentage;
  final String amountFormatted;
  final int donationCount;
  final Color color;

  const _GaugeSegment({
    required this.label,
    required this.percentage,
    required this.amountFormatted,
    required this.donationCount,
    required this.color,
  });
}

class _SemiCircleGaugePainter extends CustomPainter {
  final List<_GaugeSegment> segments;
  _SemiCircleGaugePainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final radius = math.min(size.width / 2, size.height) - strokeWidth / 2 - 4;
    final center = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (segments.isEmpty) {
      final trackPaint = Paint()
        ..color = const Color(0xFFE2E8F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);
      return;
    }

    final totalPct = segments.fold<double>(0.0, (s, e) => s + e.percentage);
    final safeTotal = totalPct <= 0 ? 100.0 : totalPct;
    final gapRad = segments.length > 1 ? 0.045 : 0.0;
    final availableRad = math.pi - gapRad * (segments.length - 1);

    double currentAngle = math.pi;
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final sweep = availableRad * (seg.percentage / safeTotal);
      if (sweep <= 0.01) continue;

      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, currentAngle, sweep, false, paint);
      currentAngle += sweep + gapRad;
    }
  }

  @override
  bool shouldRepaint(covariant _SemiCircleGaugePainter oldDelegate) =>
      oldDelegate.segments != segments;
}
