import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
class FinancialComparisonBarCard extends StatefulWidget {
  final int year;
  final List<MonthlyFinancialPoint> data;

  const FinancialComparisonBarCard({
    super.key,
    required this.year,
    required this.data,
  });

  @override
  State<FinancialComparisonBarCard> createState() =>
      _FinancialComparisonBarCardState();
}

class _FinancialComparisonBarCardState
    extends State<FinancialComparisonBarCard> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final selected =
        (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < data.length)
        ? data[_selectedIndex!]
        : null;

    double maxVal = 0;
    for (final pt in data) {
      if (pt.incomes > maxVal) maxVal = pt.incomes;
      if (pt.expenses > maxVal) maxVal = pt.expenses;
    }
    if (maxVal <= 0) maxVal = 1;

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
                      'Ingresos vs Egresos ${widget.year}',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('Toca cualquier mes para ver el balance neto'),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              _legendDot(LuminaFaithDesignSystem.primary, 'Ingresos'),
              const SizedBox(width: 10),
              _legendDot(const Color(0xFFF59E0B), 'Egresos'),
            ],
          ),
          if (selected != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    selected.month,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Ing: ${StatisticsFormatters.formatCurrency(selected.incomes)}',
                    style: const TextStyle(
                      color: Color(0xFF4ADE80),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Egr: ${StatisticsFormatters.formatCurrency(selected.expenses)}',
                    style: const TextStyle(
                      color: Color(0xFFFBBF24),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (selected.isProfit
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444))
                              .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${selected.isProfit ? "Superávit" : "Déficit"}: ${selected.difference}',
                      style: TextStyle(
                        color: selected.isProfit
                            ? const Color(0xFF34D399)
                            : const Color(0xFFFCA5A5),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (data.isEmpty)
            SizedBox(
              height: 120,
              child: Center(
                child: Text(
                  context.tr('Sin registros financieros para este año.'),
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(data.length, (i) {
                  final pt = data[i];
                  final incH = (pt.incomes / maxVal).clamp(0.03, 1.0) * 124;
                  final expH = (pt.expenses / maxVal).clamp(0.03, 1.0) * 124;
                  final isSelected = _selectedIndex == i;
                  final shortMonth = pt.month.length > 3
                      ? pt.month.substring(0, 3)
                      : pt.month;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(
                        () => _selectedIndex = isSelected ? null : i,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? LuminaFaithDesignSystem.primary.withValues(
                                  alpha: 0.08,
                                )
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  width: 6,
                                  height: pt.incomes == 0 ? 3 : incH,
                                  decoration: BoxDecoration(
                                    color: LuminaFaithDesignSystem.primary,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 6,
                                  height: pt.expenses == 0 ? 3 : expH,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              shortMonth,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSelected
                                    ? LuminaFaithDesignSystem.primary
                                    : const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}

class EventsByMonthBarCard extends StatelessWidget {
  final EventStatistics events;
  const EventsByMonthBarCard({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final data = events.chartData;
    final summary = events.summary;
    final maxCount = data.fold<int>(0, (m, p) => math.max(m, p.events));
    final safeMax = maxCount <= 0 ? 1 : maxCount;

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
                      'Eventos por Mes (${summary?.year ?? DateTime.now().year})',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary?.mostActiveMonth != null
                          ? 'Mes más activo: ${summary!.mostActiveMonth} • Prom. ${StatisticsFormatters.formatDecimal(summary.averagePerMonth)}/mes'
                          : 'Distribución anual de eventos programados',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              if (summary != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${summary.totalEvents} total',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: LuminaFaithDesignSystem.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (data.isEmpty)
            SizedBox(
              height: 110,
              child: Center(
                child: Text(
                  context.tr('Sin eventos registrados en el año.'),
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: data.map((point) {
                  final isPeak = maxCount > 0 && point.events == maxCount;
                  final barH = (point.events / safeMax).clamp(0.04, 1.0) * 96;
                  final shortMonth = point.month.length > 3
                      ? point.month.substring(0, 3)
                      : point.month;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (point.events > 0)
                            Text(
                              point.events.toString(),
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isPeak
                                    ? LuminaFaithDesignSystem.primary
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          const SizedBox(height: 3),
                          Container(
                            height: point.events == 0 ? 4 : barH,
                            decoration: BoxDecoration(
                              color: isPeak
                                  ? LuminaFaithDesignSystem.primary
                                  : (point.events == 0
                                        ? const Color(0xFFE2E8F0)
                                        : LuminaFaithDesignSystem
                                              .primaryContainer
                                              .withValues(alpha: 0.72)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            shortMonth,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: isPeak
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isPeak
                                  ? LuminaFaithDesignSystem.primary
                                  : const Color(0xFF64748B),
                            ),
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
