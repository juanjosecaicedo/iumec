import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/system_statistics.dart';
import 'statistics_formatters.dart';

class FeaturedHighlightCarousel extends StatelessWidget {
  final SystemStatistics stats;
  final VoidCallback? onTapEvents;
  final VoidCallback? onTapMembers;
  final VoidCallback? onTapFinance;

  const FeaturedHighlightCarousel({
    super.key,
    required this.stats,
    this.onTapEvents,
    this.onTapMembers,
    this.onTapFinance,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = math.min(296.0, math.max(248.0, screenWidth * 0.78));

    final memberSummary = stats.members.summary;
    final memberGrowthPct =
        memberSummary?.growthPercentage ?? stats.members.growthPercentage;

    // Compute annual financial totals from incomeVsExpenses
    double annualIncomes = 0;
    double annualExpenses = 0;
    for (final m in stats.financial.incomeVsExpenses) {
      annualIncomes += m.incomes;
      annualExpenses += m.expenses;
    }
    final finFlowVolume = annualIncomes + annualExpenses;
    final incomeSharePct = finFlowVolume > 0
        ? ((annualIncomes / finFlowVolume) * 100).round().clamp(0, 100)
        : 0;

    final cards = [
      _FeaturedMetricCardData(
        badge: 'Eventos & Aforo',
        title:
            '${stats.events.completedEvents} Realizados • ${stats.events.upcomingEventsThisWeek} Esta Sem.',
        stat1Icon: Icons.groups_2_outlined,
        stat1Text:
            '${StatisticsFormatters.formatInt(stats.events.totalAttendance)} asistencias totales',
        stat2Icon: Icons.analytics_outlined,
        stat2Text:
            'Promedio ${StatisticsFormatters.formatDecimal(stats.events.averageAttendancePerEvent)} por evento',
        ringPercent: stats.events.attendanceRate.clamp(0, 100).toDouble(),
        ringLabel: '${stats.events.attendanceRate}%',
        ringSubLabel: 'Aforo',
        gradient: const [Color(0xFF0E342B), Color(0xFF164D3E)],
        dotColor: const Color(0xFF4ADE80),
        onTap: onTapEvents,
      ),
      _FeaturedMetricCardData(
        badge: memberSummary?.period.isNotEmpty == true
            ? memberSummary!.period
            : 'Crecimiento 6M',
        title:
            '+${StatisticsFormatters.formatInt(memberSummary?.totalGrowth ?? stats.members.totalMembersCurrentMonth)} Nuevos Miembros',
        stat1Icon: Icons.person_outline,
        stat1Text:
            'Base inicial: ${StatisticsFormatters.formatInt(memberSummary?.startingTotal ?? stats.members.totalMembersPreviousMonth)}',
        stat2Icon: Icons.trending_up,
        stat2Text:
            'Prom. ${StatisticsFormatters.formatDecimal(memberSummary?.averageMonthlyGrowth ?? 0)} / mes',
        ringPercent: memberGrowthPct.clamp(0, 100).toDouble(),
        ringLabel: StatisticsFormatters.formatGrowth(memberGrowthPct),
        ringSubLabel: 'Crecim.',
        gradient: const [Color(0xFF164100), Color(0xFF265D06)],
        dotColor: const Color(0xFF86EFAC),
        onTap: onTapMembers,
      ),
      _FeaturedMetricCardData(
        badge: 'Balance ${stats.financial.year}',
        title: '${stats.incomes.totalYear} Ingresos Anuales',
        stat1Icon: Icons.account_balance_wallet_outlined,
        stat1Text: 'Mes actual: ${stats.incomes.totalMonth}',
        stat2Icon: Icons.payments_outlined,
        stat2Text:
            'Egresos año: ${StatisticsFormatters.formatCompactCurrency(annualExpenses)}',
        ringPercent: incomeSharePct.toDouble(),
        ringLabel: '$incomeSharePct%',
        ringSubLabel: 'Ingreso',
        gradient: const [Color(0xFF0F172A), Color(0xFF1E3A5F)],
        dotColor: const Color(0xFF38BDF8),
        onTap: onTapFinance,
      ),
    ];

    return SizedBox(
      height: 158,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: cardWidth,
          child: _FeaturedCard(data: cards[index]),
        ),
      ),
    );
  }
}

class _FeaturedMetricCardData {
  final String badge;
  final String title;
  final IconData stat1Icon;
  final String stat1Text;
  final IconData stat2Icon;
  final String stat2Text;
  final double ringPercent;
  final String ringLabel;
  final String ringSubLabel;
  final List<Color> gradient;
  final Color dotColor;
  final VoidCallback? onTap;

  const _FeaturedMetricCardData({
    required this.badge,
    required this.title,
    required this.stat1Icon,
    required this.stat1Text,
    required this.stat2Icon,
    required this.stat2Text,
    required this.ringPercent,
    required this.ringLabel,
    required this.ringSubLabel,
    required this.gradient,
    required this.dotColor,
    this.onTap,
  });
}

class _FeaturedCard extends StatelessWidget {
  final _FeaturedMetricCardData data;
  const _FeaturedCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: data.gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: data.gradient.first.withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: data.dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        data.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.north_east,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(data.stat1Icon, data.stat1Text),
                      const SizedBox(height: 5),
                      _infoRow(data.stat2Icon, data.stat2Text),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 58,
                  height: 58,
                  child: CustomPaint(
                    painter: _CircularProgressPainter(
                      progress: (data.ringPercent / 100.0).clamp(0.0, 1.0),
                      activeColor: data.dotColor,
                      trackColor: Colors.white.withValues(alpha: 0.18),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            data.ringLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            data.ringSubLabel,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 8.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.78), size: 13),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _CircularProgressPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 6) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor;
}
