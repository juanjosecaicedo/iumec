import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
class RadarStatsCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<ServiceAttendanceStat> stats;

  const RadarStatsCard({
    super.key,
    this.title = 'Asistencia por Culto / Servicio',
    this.subtitle = 'Distribución de asistentes en el período actual',
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final topStats = stats.take(6).toList();
    final maxVal = topStats.fold<int>(0, (m, s) => math.max(m, s.attendees));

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
            context.tr(title),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.tr(subtitle),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 11,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          if (topStats.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  context.tr('Sin asistencias a cultos registradas en este período.'),
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else if (topStats.length >= 3)
            Column(
              children: [
                Center(
                  child: SizedBox(
                    width: 240,
                    height: 210,
                    child: CustomPaint(
                      painter: _RadarPolygonPainter(
                        stats: topStats,
                        maxValue: maxVal <= 0 ? 1 : maxVal,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: topStats.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${s.service}: ${StatisticsFormatters.formatInt(s.attendees)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            )
          else
            // Graceful horizontal bar view when only 1-2 services exist
            Column(
              children: topStats.map((s) {
                final ratio = maxVal > 0
                    ? (s.attendees / maxVal).clamp(0.05, 1.0)
                    : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              s.service,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${StatisticsFormatters.formatInt(s.attendees)} asist.',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: LuminaFaithDesignSystem.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            LuminaFaithDesignSystem.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _RadarPolygonPainter extends CustomPainter {
  final List<ServiceAttendanceStat> stats;
  final int maxValue;

  _RadarPolygonPainter({required this.stats, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    final n = stats.length;
    if (n < 3) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 34;

    final webPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 4 concentric rings
    const rings = 4;
    for (int r = 1; r <= rings; r++) {
      final ringRadius = radius * (r / rings);
      final ringPath = Path();
      for (int i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final pt = Offset(
          center.dx + ringRadius * math.cos(angle),
          center.dy + ringRadius * math.sin(angle),
        );
        if (i == 0) {
          ringPath.moveTo(pt.dx, pt.dy);
        } else {
          ringPath.lineTo(pt.dx, pt.dy);
        }
      }
      ringPath.close();
      canvas.drawPath(ringPath, webPaint);
    }

    // Radial axes + Labels
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final endPt = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, endPt, webPaint);

      final labelPt = Offset(
        center.dx + (radius + 18) * math.cos(angle),
        center.dy + (radius + 14) * math.sin(angle),
      );

      final shortName = stats[i].service.length > 12
          ? '${stats[i].service.substring(0, 11)}…'
          : stats[i].service;

      final tp = TextPainter(
        text: TextSpan(
          text: '$shortName\n${stats[i].attendees}',
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
            height: 1.15,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 72);

      tp.paint(
        canvas,
        Offset(labelPt.dx - tp.width / 2, labelPt.dy - tp.height / 2),
      );
    }

    // Data polygon
    final dataPath = Path();
    final vertices = <Offset>[];
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final ratio = (stats[i].attendees / maxValue).clamp(0.1, 1.0);
      final pt = Offset(
        center.dx + (radius * ratio) * math.cos(angle),
        center.dy + (radius * ratio) * math.sin(angle),
      );
      vertices.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..color = LuminaFaithDesignSystem.primary.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = LuminaFaithDesignSystem.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    for (final pt in vertices) {
      canvas.drawCircle(pt, 4.0, Paint()..color = Colors.white);
      canvas.drawCircle(
        pt,
        2.8,
        Paint()..color = LuminaFaithDesignSystem.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPolygonPainter oldDelegate) =>
      oldDelegate.stats != stats || oldDelegate.maxValue != maxValue;
}
