import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
class ActivityHeatmapCard extends StatefulWidget {
  final Map<String, AreaChartStatistics> areaCharts;
  ActivityHeatmapCard({super.key, required this.areaCharts});

  @override
  State<ActivityHeatmapCard> createState() => _ActivityHeatmapCardState();
}

class _ActivityHeatmapCardState extends State<ActivityHeatmapCard> {
  ({int row, int col})? _selectedCell;

  List<({String key, String label, String valueKey})> _buildPillars(BuildContext context) => [
    (key: 'attendance_trend', label: context.tr('Asistencia'), valueKey: 'total'),
    (key: 'member_growth', label: context.tr('Membresía'), valueKey: 'new_members'),
    (key: 'visitor_conversion', label: context.tr('Visitantes'), valueKey: 'visitors'),
    (key: 'pastoral_care', label: context.tr('Consejería'), valueKey: 'completed'),
    (key: 'discipleship_pipeline', label: context.tr('Discipulado'), valueKey: 'enrolled'),
    (key: 'volunteer_coverage', label: context.tr('Voluntarios'), valueKey: 'approved'),
  ];

  static const _shades = [
    Color(0xFFE2E8F0), // 0 (none)
    Color(0xFFC6E4CC), // low
    Color(0xFF6BBF7E), // medium
    Color(0xFF2D8B4E), // high
    Color(0xFF164100), // peak
  ];

  @override
  Widget build(BuildContext context) {
    final rows =
        <
          ({
            String label,
            List<double> values,
            List<String> periods,
            double maxVal,
          })
        >[];

    List<String> headerPeriods = const [];

    for (final p in _buildPillars(context)) {
      final chart = widget.areaCharts[p.key];
      if (chart == null || chart.chartData.isEmpty) continue;

      // Keep at most 8 most recent buckets so cells stay legible on mobile
      final points = chart.chartData.length > 8
          ? chart.chartData.sublist(chart.chartData.length - 8)
          : chart.chartData;

      if (headerPeriods.isEmpty) {
        headerPeriods = points
            .map((pt) => StatisticsFormatters.shortAxisLabel(pt.period))
            .toList();
      }

      final values = points.map((pt) {
        if (p.valueKey == 'total' && !pt.values.containsKey('total')) {
          return pt.valueOf('members') + pt.valueOf('visitors');
        }
        return pt.valueOf(p.valueKey);
      }).toList();

      final maxVal = values.fold<double>(0.0, math.max);
      rows.add((
        label: p.label,
        values: values,
        periods: points.map((pt) => pt.period).toList(),
        maxVal: maxVal,
      ));
    }

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedInfo =
        (_selectedCell != null &&
            _selectedCell!.row < rows.length &&
            _selectedCell!.col < rows[_selectedCell!.row].values.length)
        ? (
            pillar: rows[_selectedCell!.row].label,
            period: rows[_selectedCell!.row].periods[_selectedCell!.col],
            value: rows[_selectedCell!.row].values[_selectedCell!.col],
          )
        : null;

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
            context.tr('Actividad por Ministerio'),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.tr('Intensidad relativa por área (toca un recuadro para inspeccionar)'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 11,
              color: const Color(0xFF64748B),
            ),
          ),
          if (selectedInfo != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${selectedInfo.pillar} • ${selectedInfo.period}: ',
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    StatisticsFormatters.formatInt(selectedInfo.value),
                    style: const TextStyle(
                      color: Color(0xFF4ADE80),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          // Period headers
          Row(
            children: [
              const SizedBox(width: 78),
              ...headerPeriods.map((p) {
                return Expanded(
                  child: Text(
                    p,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 6),
          // Matrix rows
          ...List.generate(rows.length, (rIdx) {
            final row = rows[rIdx];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Text(
                      row.label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...List.generate(headerPeriods.length, (cIdx) {
                    final val = cIdx < row.values.length
                        ? row.values[cIdx]
                        : 0.0;
                    final shade = _resolveShade(val, row.maxVal);
                    final isSelected =
                        _selectedCell?.row == rIdx &&
                        _selectedCell?.col == cIdx;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedCell = isSelected
                              ? null
                              : (row: rIdx, col: cIdx);
                        }),
                        child: Container(
                          height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: shade,
                            borderRadius: BorderRadius.circular(5),
                            border: isSelected
                                ? Border.all(
                                    color: const Color(0xFF0F172A),
                                    width: 1.5,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          // Intensity Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                context.tr('Menor'),
                style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 6),
              ..._shades.map(
                (c) => Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                context.tr('Mayor'),
                style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _resolveShade(double val, double maxVal) {
    if (val <= 0 || maxVal <= 0) return _shades[0];
    final ratio = val / maxVal;
    if (ratio >= 0.75) return _shades[4];
    if (ratio >= 0.50) return _shades[3];
    if (ratio >= 0.25) return _shades[2];
    return _shades[1];
  }
}
