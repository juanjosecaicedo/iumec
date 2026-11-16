import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../../../domain/entities/system_statistics.dart';
import '../../providers/statistics_provider.dart';
import '../church_selector_field.dart';
import '../member_growth_chart.dart';
import 'activity_heatmap_card.dart';
import 'area_trend_chart_card.dart';
import 'capsule_distribution_card.dart';
import 'dual_bar_chart_card.dart';
import 'featured_highlight_carousel.dart';
import 'horizontal_conversion_card.dart';
import 'radar_stats_card.dart';
import 'segmented_ring_overview_card.dart';
import 'semi_circle_gauge_card.dart';
import 'stat_kpi_card.dart';
import 'statistics_formatters.dart';

import '../../../core/l10n/app_strings.dart';
enum _DashboardTab {
  resumen('Resumen', Icons.dashboard_outlined),
  membresia('Membresía', Icons.people_outline),
  asistencia('Asistencia', Icons.insights_outlined),
  finanzas('Finanzas', Icons.account_balance_wallet_outlined),
  ministerios('Ministerios', Icons.volunteer_activism_outlined);

  final String label;
  final IconData icon;
  const _DashboardTab(this.label, this.icon);
}

class AdminStatisticsDashboard extends StatefulWidget {
  final StatisticsProvider stats;
  final List<Church> churches;

  const AdminStatisticsDashboard({
    super.key,
    required this.stats,
    required this.churches,
  });

  @override
  State<AdminStatisticsDashboard> createState() =>
      _AdminStatisticsDashboardState();
}

class _AdminStatisticsDashboardState extends State<AdminStatisticsDashboard> {
  _DashboardTab _activeTab = _DashboardTab.resumen;
  String? _selectedChurchName;

  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;

    if (stats.status == StatisticsStatus.loading &&
        stats.systemStatistics == null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(strokeWidth: 2.5),
              SizedBox(height: 12),
              Text(
                context.tr('Cargando analíticas del sistema...'),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (stats.status == StatisticsStatus.error &&
        stats.systemStatistics == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: LuminaFaithDesignSystem.error,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                stats.errorMessage ?? 'No se pudieron cargar las estadísticas.',
                style: Theme.of(context).textTheme.bodySmall!,
              ),
            ),
            TextButton(
              onPressed: stats.load,
              child: Text(
                context.tr('Reintentar'),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    final data = stats.systemStatistics;
    if (data == null) return const SizedBox.shrink();

    final authorizedChurches = _resolveAuthorizedChurches(
      widget.churches,
      stats.authorizedChurchIds,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilterControls(stats, authorizedChurches),
        const SizedBox(height: 10),
        _buildCategoryTabs(),
        const SizedBox(height: 14),
        if (stats.status == StatisticsStatus.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: LinearProgressIndicator(minHeight: 2.5),
          ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(_activeTab),
            child: switch (_activeTab) {
              _DashboardTab.resumen => _buildResumenTab(
                data,
                stats.isLoadingCharts,
              ),
              _DashboardTab.membresia => _buildMembresiaTab(
                data,
                stats.isLoadingCharts,
              ),
              _DashboardTab.asistencia => _buildAsistenciaTab(
                data,
                stats.isLoadingCharts,
              ),
              _DashboardTab.finanzas => _buildFinanzasTab(
                data,
                stats.isLoadingCharts,
              ),
              _DashboardTab.ministerios => _buildMinisteriosTab(
                data,
                stats.isLoadingCharts,
              ),
            },
          ),
        ),
      ],
    );
  }

  List<Church> _resolveAuthorizedChurches(
    List<Church> allChurches,
    List<int> authorizedIds,
  ) {
    if (authorizedIds.isEmpty) return const [];
    final allowedSet = authorizedIds.toSet();
    return allChurches.where((c) {
      final id = int.tryParse(c.id);
      return id != null && allowedSet.contains(id);
    }).toList();
  }

  Widget _buildFilterControls(
    StatisticsProvider stats,
    List<Church> authorizedChurches,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Period Segmented Selector
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: StatisticsPeriod.values.map((period) {
                  final selected = stats.selectedPeriod == period;
                  return GestureDetector(
                    onTap: () => stats.setPeriod(period),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF164100)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        period.shortLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                stats.selectedPeriod.fullLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (stats.authorizedChurchIds.length > 1 ||
            authorizedChurches.length > 1) ...[
          const SizedBox(height: 8),
          ChurchSelectorField(
            key: const ValueKey('stats_church_selector'),
            labelText: context.tr('Filtrar por sede'),
            placeholderText:
                '${context.tr('Todas las sedes')} (${stats.authorizedChurchIds.length})',
            allChurchesLabel:
                '${context.tr('Todas las sedes')} (${stats.authorizedChurchIds.length})',
            allowClear: true,
            allowedChurchIds: stats.authorizedChurchIds.toSet(),
            initialValue: stats.selectedChurchId?.toString(),
            initialName: stats.selectedChurchId == null
                ? null
                : (_selectedChurchName ??
                      authorizedChurches
                          .where(
                            (c) => int.tryParse(c.id) == stats.selectedChurchId,
                          )
                          .firstOrNull
                          ?.name),
            onNameChanged: (name) => setState(() => _selectedChurchName = name),
            onChanged: (churchIdStr) {
              final parsed = churchIdStr != null
                  ? int.tryParse(churchIdStr)
                  : null;
              if (parsed == null) {
                setState(() => _selectedChurchName = null);
              }
              stats.setChurchFilter(parsed);
            },
          ),
        ] else if (authorizedChurches.length == 1) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 13,
                color: LuminaFaithDesignSystem.primary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  authorizedChurches.first.name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: LuminaFaithDesignSystem.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_DashboardTab.values.length, (index) {
          final tab = _DashboardTab.values[index];
          final isActive = _activeTab == tab;
          return Padding(
            padding: EdgeInsets.only(
              right: index < _DashboardTab.values.length - 1 ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF164100)
                      : Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFF164100)
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 14,
                      color: isActive
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.tr(tab.label),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── 1. RESUMEN TAB ─────────────────────────────────────────────────────────
  Widget _buildResumenTab(SystemStatistics data, bool isLoadingCharts) {
    final attendanceChart = data.chart('attendance_trend');
    final pastoralChart = data.chart('pastoral_care');
    final memberGrowthChart = data.chart('member_growth');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 2x2 Primary KPI Grid
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Miembros Totales'),
                  value: StatisticsFormatters.formatInt(
                    data.members.totalMembers,
                  ),
                  subtitle:
                      '+${data.members.totalMembersCurrentMonth} este mes',
                  icon: Icons.groups_outlined,
                  iconColor: LuminaFaithDesignSystem.adaptiveAccent(
                    context,
                    LuminaFaithDesignSystem.primary,
                  ),
                  iconBgColor: LuminaFaithDesignSystem.adaptiveTintedBg(
                    context,
                    LuminaFaithDesignSystem.primary,
                    lightBg: const Color(0xFFE8F5E9),
                  ),
                  growthPercentage: data.members.growthPercentage,
                  onTap: () =>
                      setState(() => _activeTab = _DashboardTab.membresia),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Miembros Activos'),
                  value: StatisticsFormatters.formatInt(
                    data.eventAttendance.activeMembers,
                  ),
                  subtitle:
                      'Prom. ${StatisticsFormatters.formatDecimal(data.eventAttendance.currentMonthAverageAttendance)}/evento',
                  icon: Icons.how_to_reg_outlined,
                  iconColor: LuminaFaithDesignSystem.adaptiveAccent(
                    context,
                    const Color(0xFF0284C7),
                  ),
                  iconBgColor: LuminaFaithDesignSystem.adaptiveTintedBg(
                    context,
                    const Color(0xFF0284C7),
                    lightBg: const Color(0xFFE0F2FE),
                  ),
                  growthPercentage: data.eventAttendance.growthPercentage,
                  onTap: () =>
                      setState(() => _activeTab = _DashboardTab.asistencia),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Ingresos del Mes'),
                  value: data.incomes.totalMonth,
                  subtitle: 'Año: ${data.incomes.totalYear}',
                  icon: Icons.payments_outlined,
                  iconColor: LuminaFaithDesignSystem.adaptiveAccent(
                    context,
                    const Color(0xFF059669),
                  ),
                  iconBgColor: LuminaFaithDesignSystem.adaptiveTintedBg(
                    context,
                    const Color(0xFF059669),
                    lightBg: const Color(0xFFECFDF5),
                  ),
                  growthPercentage: data.incomes.growthPercentage,
                  onTap: () =>
                      setState(() => _activeTab = _DashboardTab.finanzas),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Eventos del Mes'),
                  value: StatisticsFormatters.formatInt(
                    data.events.eventsOfMonth,
                  ),
                  subtitle:
                      '${data.events.upcomingEventsThisWeek} próx. esta sem.',
                  icon: Icons.event_available_outlined,
                  iconColor: LuminaFaithDesignSystem.adaptiveAccent(
                    context,
                    const Color(0xFFD97706),
                  ),
                  iconBgColor: LuminaFaithDesignSystem.adaptiveTintedBg(
                    context,
                    const Color(0xFFD97706),
                    lightBg: const Color(0xFFFEF3C7),
                  ),
                  growthPercentage: data.events.growthPercentage,
                  onTap: () =>
                      setState(() => _activeTab = _DashboardTab.asistencia),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Dark Forest Gradient Featured Carousel
        FeaturedHighlightCarousel(
          stats: data,
          onTapEvents: () =>
              setState(() => _activeTab = _DashboardTab.asistencia),
          onTapMembers: () =>
              setState(() => _activeTab = _DashboardTab.membresia),
          onTapFinance: () =>
              setState(() => _activeTab = _DashboardTab.finanzas),
        ),
        const SizedBox(height: 14),

        // Attendance Trend Spline Area Chart
        if (attendanceChart != null) ...[
          AreaTrendChartCard(
            chart: attendanceChart,
            plottedSeriesKeys: const ['members', 'visitors'],
            tooltipExtraKeys: const ['total'],
            isLoading: isLoadingCharts,
            onExpand: () =>
                setState(() => _activeTab = _DashboardTab.asistencia),
          ),
          const SizedBox(height: 14),
        ],

        // Pastoral Care Segmented Ring Overview
        if (pastoralChart != null) ...[
          SegmentedRingOverviewCard(
            title: context.tr('Cuidado Pastoral (Citas)'),
            centerLabel: 'Citas',
            items: [
              RingOverviewItem(
                label: context.tr('Realizadas'),
                count: pastoralChart.summary.totalOf('completed').round(),
                color: const Color(0xFF10B981),
              ),
              RingOverviewItem(
                label: context.tr('Agendadas'),
                count: pastoralChart.summary.totalOf('scheduled').round(),
                color: const Color(0xFF0EA5E9),
              ),
              RingOverviewItem(
                label: context.tr('Ausencias'),
                count: pastoralChart.summary.totalOf('absent').round(),
                color: const Color(0xFFF59E0B),
              ),
              RingOverviewItem(
                label: context.tr('Canceladas'),
                count: pastoralChart.summary.totalOf('cancelled').round(),
                color: const Color(0xFFEF4444),
              ),
            ],
            onExpand: () =>
                setState(() => _activeTab = _DashboardTab.membresia),
          ),
          const SizedBox(height: 14),
        ],

        // Donation Types Semi-Circular Gauge
        SemiCircleGaugeCard(
          donations: data.financial.donationTypes,
          onExpand: () => setState(() => _activeTab = _DashboardTab.finanzas),
        ),
        const SizedBox(height: 14),

        // Spiritual Commitments Capsule Bar
        if (memberGrowthChart != null) ...[
          CapsuleDistributionCard(
            title: context.tr('Compromisos Espirituales'),
            subtitle: context.tr('Nuevos miembros, bautismos y decisiones en el período'),
            segments: [
              CapsuleSegment(
                label: context.tr('Miembros'),
                count: memberGrowthChart.summary.totalOf('new_members').round(),
                color: LuminaFaithDesignSystem.primary,
              ),
              CapsuleSegment(
                label: context.tr('Bautismos'),
                count: memberGrowthChart.summary.totalOf('baptisms').round(),
                color: const Color(0xFF0EA5E9),
              ),
              CapsuleSegment(
                label: context.tr('Decisiones'),
                count: memberGrowthChart.summary.totalOf('decisions').round(),
                color: const Color(0xFFF59E0B),
              ),
            ],
            onExpand: () =>
                setState(() => _activeTab = _DashboardTab.membresia),
          ),
          const SizedBox(height: 12),
        ],

        // Subtle shortcut banner to explore deep tabs
        InkWell(
          onTap: () => setState(() => _activeTab = _DashboardTab.ministerios),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF164100), Color(0xFF2A6C00)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_graph, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Explora Asistencia, Finanzas, Discipulado y Voluntariado en las pestañas superiores'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── 2. MEMBRESÍA TAB ───────────────────────────────────────────────────────
  Widget _buildMembresiaTab(SystemStatistics data, bool isLoadingCharts) {
    final memberGrowthChart = data.chart('member_growth');
    final visitorChart = data.chart('visitor_conversion');
    final pastoralChart = data.chart('pastoral_care');
    final activePct = data.members.totalMembers > 0
        ? ((data.eventAttendance.activeMembers / data.members.totalMembers) *
                  100)
              .round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Nuevos este Mes'),
                  value: StatisticsFormatters.formatInt(
                    data.members.totalMembersCurrentMonth,
                  ),
                  subtitle:
                      'Mes anterior: ${data.members.totalMembersPreviousMonth}',
                  icon: Icons.person_add_alt_outlined,
                  growthPercentage: data.members.growthPercentage,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Tasa de Actividad'),
                  value: '$activePct%',
                  subtitle:
                      '${data.eventAttendance.activeMembers} de ${data.members.totalMembers} activos',
                  icon: Icons.verified_user_outlined,
                  iconColor: LuminaFaithDesignSystem.adaptiveAccent(
                    context,
                    const Color(0xFF059669),
                  ),
                  iconBgColor: LuminaFaithDesignSystem.adaptiveTintedBg(
                    context,
                    const Color(0xFF059669),
                    lightBg: const Color(0xFFECFDF5),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 6-month member growth bar summary card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Nuevos Miembros (6 Meses)'),
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (data.members.summary?.period.isNotEmpty == true) ...[
                    const SizedBox(width: 8),
                    Text(
                      data.members.summary!.period,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              if (data.members.summary != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _miniMetricChip(
                      'Inicio',
                      StatisticsFormatters.formatInt(
                        data.members.summary!.startingTotal,
                      ),
                    ),
                    _miniMetricChip(
                      'Crecimiento',
                      '+${StatisticsFormatters.formatInt(data.members.summary!.totalGrowth)}',
                    ),
                    _miniMetricChip(
                      'Promedio',
                      '${StatisticsFormatters.formatDecimal(data.members.summary!.averageMonthlyGrowth)}/mes',
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              MemberGrowthChart(data: data.members.chartData),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (memberGrowthChart != null) ...[
          AreaTrendChartCard(
            chart: memberGrowthChart,
            isLoading: isLoadingCharts,
          ),
          const SizedBox(height: 14),
        ],

        if (visitorChart != null) ...[
          HorizontalConversionCard(
            title: context.tr('Resumen de Consolidación de Visitantes'),
            headlineLabel: 'Visitantes:',
            headlineValue: visitorChart.summary.totalOf('visitors').round(),
            growthPercentage: visitorChart.summary.growthPercentage,
            stages: [
              ConversionStageItem(
                label: context.tr('Visitantes'),
                count: visitorChart.summary.totalOf('visitors').round(),
                color: LuminaFaithDesignSystem.primary,
              ),
              ConversionStageItem(
                label: context.tr('Seguimientos'),
                count: visitorChart.summary.totalOf('followups').round(),
                color: const Color(0xFF0EA5E9),
              ),
              ConversionStageItem(
                label: context.tr('Convertidos'),
                count: visitorChart.summary.totalOf('conversions').round(),
                color: const Color(0xFF10B981),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AreaTrendChartCard(chart: visitorChart, isLoading: isLoadingCharts),
          const SizedBox(height: 14),
        ],

        if (pastoralChart != null) ...[
          SegmentedRingOverviewCard(
            title: context.tr('Cuidado Pastoral (Citas)'),
            centerLabel: 'Citas',
            items: [
              RingOverviewItem(
                label: context.tr('Realizadas'),
                count: pastoralChart.summary.totalOf('completed').round(),
                color: const Color(0xFF10B981),
              ),
              RingOverviewItem(
                label: context.tr('Agendadas'),
                count: pastoralChart.summary.totalOf('scheduled').round(),
                color: const Color(0xFF0EA5E9),
              ),
              RingOverviewItem(
                label: context.tr('Ausencias'),
                count: pastoralChart.summary.totalOf('absent').round(),
                color: const Color(0xFFF59E0B),
              ),
              RingOverviewItem(
                label: context.tr('Canceladas'),
                count: pastoralChart.summary.totalOf('cancelled').round(),
                color: const Color(0xFFEF4444),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AreaTrendChartCard(chart: pastoralChart, isLoading: isLoadingCharts),
        ],
      ],
    );
  }

  // ── 3. ASISTENCIA TAB ──────────────────────────────────────────────────────
  Widget _buildAsistenciaTab(SystemStatistics data, bool isLoadingCharts) {
    final attendanceChart = data.chart('attendance_trend');
    final eventPerformanceChart = data.chart('event_performance');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Prom. por Evento'),
                  value: StatisticsFormatters.formatDecimal(
                    data.eventAttendance.currentMonthAverageAttendance,
                  ),
                  subtitle:
                      'Histórico: ${StatisticsFormatters.formatDecimal(data.eventAttendance.overallAverageAttendance)}/evento',
                  icon: Icons.groups_outlined,
                  growthPercentage: data.eventAttendance.growthPercentage,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Tasa de Aforo'),
                  value: '${data.events.attendanceRate}%',
                  subtitle:
                      '${StatisticsFormatters.formatInt(data.events.totalAttendance)} asistencias',
                  icon: Icons.event_seat_outlined,
                  iconColor: const Color(0xFFD97706),
                  iconBgColor: const Color(0xFFFEF3C7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        RadarStatsCard(stats: data.eventAttendance.weeklyAttendanceStats),
        const SizedBox(height: 14),

        if (attendanceChart != null) ...[
          AreaTrendChartCard(
            chart: attendanceChart,
            plottedSeriesKeys: const ['members', 'visitors'],
            tooltipExtraKeys: const ['total'],
            isLoading: isLoadingCharts,
          ),
          const SizedBox(height: 14),
        ],

        if (eventPerformanceChart != null) ...[
          AreaTrendChartCard(
            chart: eventPerformanceChart,
            isLoading: isLoadingCharts,
          ),
          const SizedBox(height: 14),
        ],

        EventsByMonthBarCard(events: data.events),
      ],
    );
  }

  // ── 4. FINANZAS TAB ────────────────────────────────────────────────────────
  Widget _buildFinanzasTab(SystemStatistics data, bool isLoadingCharts) {
    final financialFlow = data.chart('financial_flow');
    final donationTrends = data.chart('donation_trends');
    final inventoryChart = data.chart('inventory_valuation');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Ingresos del Mes'),
                  value: data.incomes.totalMonth,
                  subtitle:
                      'Vs mes ant.: ${StatisticsFormatters.formatCompactCurrency(data.incomes.vsPreviousMonth)}',
                  icon: Icons.payments_outlined,
                  iconColor: const Color(0xFF059669),
                  iconBgColor: const Color(0xFFECFDF5),
                  growthPercentage: data.incomes.growthPercentage,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatKpiCard(
                  label: context.tr('Ingresos Semana'),
                  value: StatisticsFormatters.formatCurrency(
                    data.incomes.totalWeek,
                  ),
                  subtitle: 'Año: ${data.incomes.totalYear}',
                  icon: Icons.calendar_today_outlined,
                  iconColor: const Color(0xFF0284C7),
                  iconBgColor: const Color(0xFFE0F2FE),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (financialFlow != null) ...[
          AreaTrendChartCard(
            chart: financialFlow,
            plottedSeriesKeys: const ['incomes', 'expenses'],
            tooltipExtraKeys: const ['net'],
            isCurrency: true,
            isLoading: isLoadingCharts,
          ),
          const SizedBox(height: 14),
        ],

        FinancialComparisonBarCard(
          year: data.financial.year,
          data: data.financial.incomeVsExpenses,
        ),
        const SizedBox(height: 14),

        SemiCircleGaugeCard(donations: data.financial.donationTypes),
        const SizedBox(height: 14),

        if (donationTrends != null) ...[
          AreaTrendChartCard(
            chart: donationTrends,
            plottedSeriesKeys: const ['amount'],
            tooltipExtraKeys: const ['count'],
            isCurrency: true,
            isLoading: isLoadingCharts,
          ),
          const SizedBox(height: 14),
        ],

        if (inventoryChart != null) ...[
          AreaTrendChartCard(
            chart: inventoryChart,
            plottedSeriesKeys: const ['total_value'],
            tooltipExtraKeys: const ['items_count'],
            isCurrency: true,
            isLoading: isLoadingCharts,
          ),
        ],
      ],
    );
  }

  // ── 5. MINISTERIOS TAB ─────────────────────────────────────────────────────
  Widget _buildMinisteriosTab(SystemStatistics data, bool isLoadingCharts) {
    final discipleship = data.chart('discipleship_pipeline');
    final volunteers = data.chart('volunteer_coverage');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActivityHeatmapCard(areaCharts: data.areaCharts),
        const SizedBox(height: 14),

        if (discipleship != null) ...[
          HorizontalConversionCard(
            title: context.tr('Resumen de Discipulado y Formación'),
            headlineLabel: 'Inscripciones:',
            headlineValue: discipleship.summary.totalOf('enrolled').round(),
            growthPercentage: discipleship.summary.growthPercentage,
            stages: [
              ConversionStageItem(
                label: context.tr('Inscripciones'),
                count: discipleship.summary.totalOf('enrolled').round(),
                color: LuminaFaithDesignSystem.primary,
              ),
              ConversionStageItem(
                label: context.tr('Graduados'),
                count: discipleship.summary.totalOf('completed').round(),
                color: const Color(0xFF10B981),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AreaTrendChartCard(chart: discipleship, isLoading: isLoadingCharts),
          const SizedBox(height: 14),
        ],

        if (volunteers != null) ...[
          HorizontalConversionCard(
            title: context.tr('Resumen de Voluntariado Ministerial'),
            headlineLabel: 'Postulaciones:',
            headlineValue: volunteers.summary.totalOf('enrolled').round(),
            growthPercentage: volunteers.summary.growthPercentage,
            stages: [
              ConversionStageItem(
                label: context.tr('Postulaciones'),
                count: volunteers.summary.totalOf('enrolled').round(),
                color: const Color(0xFF0EA5E9),
              ),
              ConversionStageItem(
                label: context.tr('Aprobados'),
                count: volunteers.summary.totalOf('approved').round(),
                color: LuminaFaithDesignSystem.primary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          AreaTrendChartCard(chart: volunteers, isLoading: isLoadingCharts),
        ],
      ],
    );
  }

  Widget _miniMetricChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 11),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
