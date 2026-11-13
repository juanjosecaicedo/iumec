import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
class AreaTrendChartCard extends StatefulWidget {
  final AreaChartStatistics chart;
  final List<String>? plottedSeriesKeys;
  final List<String>? tooltipExtraKeys;
  final bool isCurrency;
  final bool isLoading;
  final VoidCallback? onExpand;

  const AreaTrendChartCard({
    super.key,
    required this.chart,
    this.plottedSeriesKeys,
    this.tooltipExtraKeys,
    this.isCurrency = false,
    this.isLoading = false,
    this.onExpand,
  });

  @override
  State<AreaTrendChartCard> createState() => _AreaTrendChartCardState();
}

class _AreaTrendChartCardState extends State<AreaTrendChartCard> {
  int? _selectedIndex;
  final Set<String> _hiddenSeries = {};

  List<String> get _plottedKeys {
    if (widget.plottedSeriesKeys != null &&
        widget.plottedSeriesKeys!.isNotEmpty) {
      return widget.plottedSeriesKeys!
          .where((k) => widget.chart.chartConfig.containsKey(k))
          .toList();
    }
    return widget.chart.chartConfig.keys.toList();
  }

  List<String> get _visibleKeys {
    final keys = _plottedKeys.where((k) => !_hiddenSeries.contains(k)).toList();
    return keys.isEmpty ? _plottedKeys : keys;
  }

  @override
  void didUpdateWidget(covariant AreaTrendChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chart.chartData.length != widget.chart.chartData.length) {
      _selectedIndex = null;
    }
  }

  String _formatVal(double val) {
    if (widget.isCurrency) {
      return StatisticsFormatters.formatCurrency(val);
    }
    return StatisticsFormatters.formatDecimal(val);
  }

  String _formatAxisVal(double val) {
    if (widget.isCurrency) {
      return StatisticsFormatters.formatCompactCurrency(val);
    }
    return StatisticsFormatters.formatCompactNumber(val);
  }

  @override
  Widget build(BuildContext context) {
    final chart = widget.chart;
    final keys = _plottedKeys;
    final visible = _visibleKeys;
    final data = chart.chartData;
    final growth = chart.summary.growthPercentage;
    final isUp = growth >= 0;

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
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chart.title.isNotEmpty ? chart.title : context.tr('Tendencia'),
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (chart.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        chart.description,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.onExpand != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: widget.onExpand,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.north_east,
                      size: 15,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // Summary metric + Growth Pill
          Row(
            children: [
              Text(
                widget.isCurrency
                    ? StatisticsFormatters.formatCompactCurrency(
                        chart.summary.total,
                      )
                    : StatisticsFormatters.formatInt(chart.summary.total),
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: growth == 0
                      ? const Color(0xFFF1F5F9)
                      : (isUp
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      StatisticsFormatters.formatGrowth(growth),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: growth == 0
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : (isUp
                                  ? const Color(0xFF059669)
                                  : LuminaFaithDesignSystem.error),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      growth == 0
                          ? Icons.remove
                          : (isUp ? Icons.north_east : Icons.south_east),
                      size: 11,
                      color: growth == 0
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : (isUp
                                ? const Color(0xFF059669)
                                : LuminaFaithDesignSystem.error),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.isLoading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (chart.summary.peak.value > 0)
                Expanded(
                  child: Text(
                    'Pico: ${widget.isCurrency ? StatisticsFormatters.formatCompactCurrency(chart.summary.peak.value) : StatisticsFormatters.formatInt(chart.summary.peak.value)}',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Interactive Series Legend
          if (keys.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: List.generate(keys.length, (idx) {
                final key = keys[idx];
                final cfg = chart.chartConfig[key];
                final color = StatisticsFormatters.resolveSeriesColor(
                  cfg?.color ?? '',
                  idx,
                );
                final isHidden = _hiddenSeries.contains(key);
                final seriesTotal = chart.summary.totalOf(key);

                return GestureDetector(
                  onTap: keys.length > 1
                      ? () {
                          setState(() {
                            if (isHidden) {
                              _hiddenSeries.remove(key);
                            } else if (_visibleKeys.length > 1) {
                              _hiddenSeries.add(key);
                            }
                          });
                        }
                      : null,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: isHidden ? 0.4 : 1.0,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${cfg?.label ?? key} (${widget.isCurrency ? StatisticsFormatters.formatCompactCurrency(seriesTotal) : StatisticsFormatters.formatInt(seriesTotal)})',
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
                    ),
                  ),
                );
              }),
            ),
          const SizedBox(height: 14),
          // Chart Canvas
          if (data.isEmpty)
            SizedBox(
              height: 140,
              child: Center(
                child: Text(
                  context.tr('Sin datos disponibles para este período.'),
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth = constraints.maxWidth;
                const leftAxisWidth = 42.0;
                const rightPad = 10.0;
                final plotWidth = math.max(
                  10.0,
                  chartWidth - leftAxisWidth - rightPad,
                );

                // Compute global min/max across visible series
                double maxVal = 0;
                for (final point in data) {
                  for (final k in visible) {
                    final v = point.valueOf(k);
                    if (v > maxVal) maxVal = v;
                  }
                }
                if (maxVal <= 0) maxVal = 1.0;

                // Selected point info for dark tooltip
                final selected =
                    (_selectedIndex != null &&
                        _selectedIndex! >= 0 &&
                        _selectedIndex! < data.length)
                    ? data[_selectedIndex!]
                    : null;

                return Column(
                  children: [
                    if (selected != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              selected.period.isNotEmpty
                                  ? selected.period
                                  : selected.date,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            ...visible.map((k) {
                              final idx = keys.indexOf(k);
                              final color =
                                  StatisticsFormatters.resolveSeriesColor(
                                    chart.chartConfig[k]?.color ?? '',
                                    idx,
                                  );
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${chart.chartConfig[k]?.label ?? k}: ${_formatVal(selected.valueOf(k))}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              );
                            }),
                            if (widget.tooltipExtraKeys != null)
                              ...widget.tooltipExtraKeys!.map((extraKey) {
                                final cfg = chart.chartConfig[extraKey];
                                final val = selected.valueOf(extraKey);
                                final isCurrencyExtra =
                                    widget.isCurrency &&
                                    extraKey != 'count' &&
                                    extraKey != 'items_count';
                                final formatted = isCurrencyExtra
                                    ? StatisticsFormatters.formatCurrency(val)
                                    : StatisticsFormatters.formatDecimal(val);
                                return Text(
                                  '${cfg?.label ?? extraKey}: $formatted',
                                  style: const TextStyle(
                                    color: Color(0xFF34D399),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) => _updateSelection(
                        details.localPosition.dx,
                        leftAxisWidth,
                        plotWidth,
                        data.length,
                      ),
                      onHorizontalDragUpdate: (details) => _updateSelection(
                        details.localPosition.dx,
                        leftAxisWidth,
                        plotWidth,
                        data.length,
                      ),
                      child: SizedBox(
                        height: 175,
                        width: chartWidth,
                        child: CustomPaint(
                          painter: _SplineAreaChartPainter(
                            data: data,
                            seriesKeys: visible,
                            allSeriesKeys: keys,
                            chartConfig: chart.chartConfig,
                            maxValue: maxVal,
                            selectedIndex: _selectedIndex,
                            leftAxisWidth: leftAxisWidth,
                            rightPad: rightPad,
                            axisFormatter: _formatAxisVal,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  void _updateSelection(
    double dx,
    double leftAxisWidth,
    double plotWidth,
    int count,
  ) {
    if (count <= 0) return;
    if (count == 1) {
      setState(() => _selectedIndex = 0);
      return;
    }
    final rel = ((dx - leftAxisWidth) / plotWidth).clamp(0.0, 1.0);
    final idx = (rel * (count - 1)).round().clamp(0, count - 1);
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
    }
  }
}

class _SplineAreaChartPainter extends CustomPainter {
  final List<AreaChartPoint> data;
  final List<String> seriesKeys;
  final List<String> allSeriesKeys;
  final Map<String, AreaChartSeriesConfig> chartConfig;
  final double maxValue;
  final int? selectedIndex;
  final double leftAxisWidth;
  final double rightPad;
  final String Function(double) axisFormatter;

  _SplineAreaChartPainter({
    required this.data,
    required this.seriesKeys,
    required this.allSeriesKeys,
    required this.chartConfig,
    required this.maxValue,
    required this.selectedIndex,
    required this.leftAxisWidth,
    required this.rightPad,
    required this.axisFormatter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 10.0;
    const bottomPad = 24.0;
    final plotWidth = math.max(10.0, size.width - leftAxisWidth - rightPad);
    final plotHeight = math.max(10.0, size.height - topPad - bottomPad);

    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;

    // Draw 4 horizontal gridlines & Y labels
    const steps = 3;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = topPad + plotHeight * (1 - t);
      _drawDashedHorizontalLine(
        canvas,
        leftAxisWidth,
        size.width - rightPad,
        y,
        gridPaint,
      );

      final labelVal = maxValue * t;
      final textPainter = TextPainter(
        text: TextSpan(
          text: axisFormatter(labelVal),
          style: const TextStyle(
            fontSize: 9.5,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftAxisWidth - 4);
      textPainter.paint(
        canvas,
        Offset(leftAxisWidth - textPainter.width - 6, y - 6),
      );
    }

    final count = data.length;
    double xAt(int i) {
      if (count <= 1) return leftAxisWidth + plotWidth / 2;
      return leftAxisWidth + (plotWidth * i / (count - 1));
    }

    double yAt(double val) {
      final ratio = (val / maxValue).clamp(0.0, 1.0);
      return topPad + plotHeight * (1 - ratio);
    }

    // Draw area + spline for each visible series (reverse order so primary stays crisp)
    for (final key in seriesKeys.reversed) {
      final colorIdx = allSeriesKeys.indexOf(key);
      final color = StatisticsFormatters.resolveSeriesColor(
        chartConfig[key]?.color ?? '',
        colorIdx >= 0 ? colorIdx : 0,
      );

      final points = <Offset>[
        for (int i = 0; i < count; i++)
          Offset(xAt(i), yAt(data[i].valueOf(key))),
      ];

      final linePath = _buildSmoothPath(points);
      final areaPath = Path.from(linePath)
        ..lineTo(points.last.dx, topPad + plotHeight)
        ..lineTo(points.first.dx, topPad + plotHeight)
        ..close();

      final areaPaint = Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.24),
                color.withValues(alpha: 0.01),
              ],
            ).createShader(
              Rect.fromLTWH(leftAxisWidth, topPad, plotWidth, plotHeight),
            );

      canvas.drawPath(areaPath, areaPaint);

      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, strokePaint);
    }

    // Vertical crosshair for selected index
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < count) {
      final selX = xAt(selectedIndex!);
      final crosshairPaint = Paint()
        ..color = const Color(0xFF0F172A).withValues(alpha: 0.35)
        ..strokeWidth = 1.2;
      _drawDashedVerticalLine(
        canvas,
        selX,
        topPad,
        topPad + plotHeight,
        crosshairPaint,
      );

      for (final key in seriesKeys) {
        final colorIdx = allSeriesKeys.indexOf(key);
        final color = StatisticsFormatters.resolveSeriesColor(
          chartConfig[key]?.color ?? '',
          colorIdx >= 0 ? colorIdx : 0,
        );
        final pt = Offset(selX, yAt(data[selectedIndex!].valueOf(key)));
        canvas.drawCircle(pt, 5.5, Paint()..color = Colors.white);
        canvas.drawCircle(pt, 4.0, Paint()..color = color);
      }
    } else if (count <= 14) {
      // Subtle dots for sparse timelines
      for (final key in seriesKeys) {
        final colorIdx = allSeriesKeys.indexOf(key);
        final color = StatisticsFormatters.resolveSeriesColor(
          chartConfig[key]?.color ?? '',
          colorIdx >= 0 ? colorIdx : 0,
        );
        for (int i = 0; i < count; i++) {
          final pt = Offset(xAt(i), yAt(data[i].valueOf(key)));
          canvas.drawCircle(pt, 3.0, Paint()..color = Colors.white);
          canvas.drawCircle(pt, 2.0, Paint()..color = color);
        }
      }
    }

    // Draw X-axis labels (max ~6 labels so they never overlap)
    final labelStep = math.max(1, (count / 6).ceil());
    for (int i = 0; i < count; i++) {
      final isFirst = i == 0;
      final isLast = i == count - 1;
      final isTick = i % labelStep == 0;
      if (!isFirst && !isLast && !isTick) continue;
      if (!isFirst && isLast && (count - 1) % labelStep < labelStep / 2) {
        // Skip crowded neighbor before last
      }

      final text = StatisticsFormatters.shortAxisLabel(data[i].period);
      final isSelected = selectedIndex == i;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF64748B)
                : const Color(0xFF94A3B8),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final rawX = xAt(i) - tp.width / 2;
      final clampedX = rawX.clamp(
        leftAxisWidth,
        size.width - rightPad - tp.width,
      );
      tp.paint(canvas, Offset(clampedX, topPad + plotHeight + 6));
    }
  }

  Path _buildSmoothPath(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 1) return path;
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    return path;
  }

  void _drawDashedHorizontalLine(
    Canvas canvas,
    double startX,
    double endX,
    double y,
    Paint paint,
  ) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double x = startX;
    while (x < endX) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dashWidth, endX), y),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  void _drawDashedVerticalLine(
    Canvas canvas,
    double x,
    double startY,
    double endY,
    Paint paint,
  ) {
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    double y = startY;
    while (y < endY) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + dashWidth, endY)),
        paint,
      );
      y += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _SplineAreaChartPainter oldDelegate) =>
      oldDelegate.data != data ||
      oldDelegate.seriesKeys != seriesKeys ||
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.maxValue != maxValue;
}
