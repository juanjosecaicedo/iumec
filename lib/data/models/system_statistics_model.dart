import '../../domain/entities/system_statistics.dart';
import 'member_statistics_model.dart';

class EventMonthPointModel extends EventMonthPoint {
  const EventMonthPointModel({required super.month, required super.events});

  factory EventMonthPointModel.fromJson(Map<String, dynamic> json) {
    return EventMonthPointModel(
      month: json['month'] as String? ?? '',
      events: (json['events'] as num?)?.toInt() ?? 0,
    );
  }
}

class EventsChartSummaryModel extends EventsChartSummary {
  const EventsChartSummaryModel({
    required super.totalEvents,
    required super.averagePerMonth,
    super.mostActiveMonth,
    super.leastActiveMonth,
    required super.year,
  });

  factory EventsChartSummaryModel.fromJson(Map<String, dynamic> json) {
    return EventsChartSummaryModel(
      totalEvents: (json['total_events'] as num?)?.toInt() ?? 0,
      averagePerMonth: (json['average_per_month'] as num?)?.toDouble() ?? 0.0,
      mostActiveMonth: json['most_active_month'] as String?,
      leastActiveMonth: json['least_active_month'] as String?,
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
    );
  }
}

class EventStatisticsModel extends EventStatistics {
  const EventStatisticsModel({
    required super.eventsOfMonth,
    required super.totalEventsCurrentMonth,
    required super.totalEventsPreviousMonth,
    required super.growthPercentage,
    required super.completedEvents,
    required super.upcomingEventsThisWeek,
    required super.totalAttendance,
    required super.averageAttendancePerEvent,
    required super.attendanceRate,
    super.chartData,
    super.summary,
  });

  factory EventStatisticsModel.fromJson(Map<String, dynamic> json) {
    final chartWrapper = json['events_by_month_chart'] as Map<String, dynamic>?;
    final rawChart = chartWrapper?['chart_data'] as List<dynamic>? ?? [];
    final rawSummary = chartWrapper?['summary'] as Map<String, dynamic>?;

    return EventStatisticsModel(
      eventsOfMonth: (json['events_of_month'] as num?)?.toInt() ?? 0,
      totalEventsCurrentMonth:
          (json['total_events_current_month'] as num?)?.toInt() ?? 0,
      totalEventsPreviousMonth:
          (json['total_events_previous_month'] as num?)?.toInt() ?? 0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      completedEvents: (json['completed_events'] as num?)?.toInt() ?? 0,
      upcomingEventsThisWeek:
          (json['upcoming_events_this_week'] as num?)?.toInt() ?? 0,
      totalAttendance: (json['total_attendance'] as num?)?.toInt() ?? 0,
      averageAttendancePerEvent:
          (json['average_attendance_per_event'] as num?)?.toDouble() ?? 0.0,
      attendanceRate: (json['attendance_rate'] as num?)?.toInt() ?? 0,
      chartData: rawChart
          .whereType<Map<String, dynamic>>()
          .map(EventMonthPointModel.fromJson)
          .toList(),
      summary: rawSummary != null
          ? EventsChartSummaryModel.fromJson(rawSummary)
          : null,
    );
  }
}

class IncomeStatisticsModel extends IncomeStatistics {
  const IncomeStatisticsModel({
    required super.totalIncomesCurrentMonth,
    required super.totalIncomesPreviousMonth,
    required super.growthPercentage,
    required super.totalWeek,
    required super.totalMonth,
    required super.totalYear,
    required super.vsPreviousMonth,
  });

  factory IncomeStatisticsModel.fromJson(Map<String, dynamic> json) {
    return IncomeStatisticsModel(
      totalIncomesCurrentMonth:
          (json['total_incomes_current_month'] as num?)?.toDouble() ?? 0.0,
      totalIncomesPreviousMonth:
          (json['total_incomes_previous_month'] as num?)?.toDouble() ?? 0.0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      totalWeek: (json['total_week'] as num?)?.toDouble() ?? 0.0,
      totalMonth: json['total_month'] as String? ?? '\$0',
      totalYear: json['total_year'] as String? ?? '\$0',
      vsPreviousMonth: (json['vs_previous_month'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ServiceAttendanceStatModel extends ServiceAttendanceStat {
  const ServiceAttendanceStatModel({
    required super.service,
    required super.attendees,
  });

  factory ServiceAttendanceStatModel.fromJson(Map<String, dynamic> json) {
    return ServiceAttendanceStatModel(
      service: json['service'] as String? ?? '',
      attendees: (json['attendees'] as num?)?.toInt() ?? 0,
    );
  }
}

class EventAttendanceStatisticsModel extends EventAttendanceStatistics {
  const EventAttendanceStatisticsModel({
    required super.overallAverageAttendance,
    required super.currentMonthAverageAttendance,
    required super.previousMonthAverageAttendance,
    required super.growthPercentage,
    required super.eventsByMonth,
    required super.eventsByDateRange,
    required super.activeMembers,
    super.weeklyAttendanceStats,
  });

  factory EventAttendanceStatisticsModel.fromJson(Map<String, dynamic> json) {
    final rawWeekly = json['weekly_attendance_stats'] as List<dynamic>? ?? [];
    return EventAttendanceStatisticsModel(
      overallAverageAttendance:
          (json['overall_average_attendance'] as num?)?.toDouble() ?? 0.0,
      currentMonthAverageAttendance:
          (json['current_month_average_attendance'] as num?)?.toDouble() ?? 0.0,
      previousMonthAverageAttendance:
          (json['previous_month_average_attendance'] as num?)?.toDouble() ??
          0.0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      eventsByMonth: (json['events_by_month'] as num?)?.toInt() ?? 0,
      eventsByDateRange: (json['events_by_date_range'] as num?)?.toInt() ?? 0,
      activeMembers: (json['active_members'] as num?)?.toInt() ?? 0,
      weeklyAttendanceStats: rawWeekly
          .whereType<Map<String, dynamic>>()
          .map(ServiceAttendanceStatModel.fromJson)
          .toList(),
    );
  }
}

class MonthlyFinancialPointModel extends MonthlyFinancialPoint {
  const MonthlyFinancialPointModel({
    required super.month,
    required super.incomes,
    required super.expenses,
    required super.difference,
    required super.isProfit,
  });

  factory MonthlyFinancialPointModel.fromJson(Map<String, dynamic> json) {
    return MonthlyFinancialPointModel(
      month: json['month'] as String? ?? '',
      incomes: (json['incomes'] as num?)?.toDouble() ?? 0.0,
      expenses: (json['expenses'] as num?)?.toDouble() ?? 0.0,
      difference: json['difference'] as String? ?? '\$0',
      isProfit: json['is_profit'] as bool? ?? true,
    );
  }
}

class DonationCategoryStatModel extends DonationCategoryStat {
  const DonationCategoryStatModel({
    required super.category,
    required super.amount,
    required super.percentage,
    required super.donationCount,
    required super.campaignCount,
    super.fill,
  });

  factory DonationCategoryStatModel.fromJson(Map<String, dynamic> json) {
    return DonationCategoryStatModel(
      category: json['category'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      donationCount: (json['donation_count'] as num?)?.toInt() ?? 0,
      campaignCount: (json['campaign_count'] as num?)?.toInt() ?? 0,
      fill: json['fill'] as String?,
    );
  }
}

class DonationLegendItemModel extends DonationLegendItem {
  const DonationLegendItemModel({
    required super.name,
    super.color,
    required super.percentage,
    required super.amount,
  });

  factory DonationLegendItemModel.fromJson(Map<String, dynamic> json) {
    return DonationLegendItemModel(
      name: json['name'] as String? ?? '',
      color: json['color'] as String?,
      percentage: json['percentage']?.toString() ?? '0%',
      amount: json['amount'] as String? ?? '\$0',
    );
  }
}

class DonationSummaryModel extends DonationSummary {
  const DonationSummaryModel({
    required super.total,
    required super.categoriesCount,
    required super.totalDonations,
    required super.totalCampaigns,
  });

  factory DonationSummaryModel.fromJson(Map<String, dynamic> json) {
    return DonationSummaryModel(
      total: json['total'] as String? ?? '\$0',
      categoriesCount: (json['categories_count'] as num?)?.toInt() ?? 0,
      totalDonations: (json['total_donations'] as num?)?.toInt() ?? 0,
      totalCampaigns: (json['total_campaigns'] as num?)?.toInt() ?? 0,
    );
  }
}

class DonationTypesBreakdownModel extends DonationTypesBreakdown {
  const DonationTypesBreakdownModel({
    super.tooltipData,
    super.legend,
    required super.summary,
  });

  factory DonationTypesBreakdownModel.fromJson(Map<String, dynamic> json) {
    final rawTooltip = json['tooltip_data'] as List<dynamic>? ?? [];
    final rawLegend = json['legend'] as List<dynamic>? ?? [];
    final rawSummary = json['summary'] as Map<String, dynamic>? ?? {};

    return DonationTypesBreakdownModel(
      tooltipData: rawTooltip
          .whereType<Map<String, dynamic>>()
          .map(DonationCategoryStatModel.fromJson)
          .toList(),
      legend: rawLegend
          .whereType<Map<String, dynamic>>()
          .map(DonationLegendItemModel.fromJson)
          .toList(),
      summary: DonationSummaryModel.fromJson(rawSummary),
    );
  }
}

class FinancialStatisticsModel extends FinancialStatistics {
  const FinancialStatisticsModel({
    required super.year,
    super.incomeVsExpenses,
    required super.donationTypes,
  });

  factory FinancialStatisticsModel.fromJson(Map<String, dynamic> json) {
    final iveWrapper = json['income_vs_expenses'] as Map<String, dynamic>? ?? {};
    final rawIve = iveWrapper['tooltip_data'] as List<dynamic>? ?? [];
    final rawDonations = json['donation_types'] as Map<String, dynamic>? ?? {};

    return FinancialStatisticsModel(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      incomeVsExpenses: rawIve
          .whereType<Map<String, dynamic>>()
          .map(MonthlyFinancialPointModel.fromJson)
          .toList(),
      donationTypes: DonationTypesBreakdownModel.fromJson(rawDonations),
    );
  }
}

class AreaChartPointModel extends AreaChartPoint {
  const AreaChartPointModel({
    required super.date,
    required super.period,
    super.values,
  });

  factory AreaChartPointModel.fromJson(Map<String, dynamic> json) {
    final parsedValues = <String, double>{};
    for (final entry in json.entries) {
      if (entry.key == 'date' || entry.key == 'period') continue;
      final val = entry.value;
      if (val is num) {
        parsedValues[entry.key] = val.toDouble();
      } else if (val is String) {
        final parsed = double.tryParse(val);
        if (parsed != null) parsedValues[entry.key] = parsed;
      }
    }
    return AreaChartPointModel(
      date: json['date'] as String? ?? '',
      period: json['period'] as String? ?? '',
      values: parsedValues,
    );
  }
}

class AreaChartSeriesConfigModel extends AreaChartSeriesConfig {
  const AreaChartSeriesConfigModel({
    required super.key,
    required super.label,
    required super.color,
  });

  factory AreaChartSeriesConfigModel.fromJson(
    String key,
    Map<String, dynamic> json,
  ) {
    return AreaChartSeriesConfigModel(
      key: key,
      label: json['label'] as String? ?? key,
      color: json['color'] as String? ?? '',
    );
  }
}

class AreaChartPeakModel extends AreaChartPeak {
  const AreaChartPeakModel({super.date, required super.value});

  factory AreaChartPeakModel.fromJson(Map<String, dynamic> json) {
    return AreaChartPeakModel(
      date: json['date'] as String?,
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class AreaChartSummaryModel extends AreaChartSummary {
  const AreaChartSummaryModel({
    required super.total,
    required super.average,
    required super.growthPercentage,
    required super.peak,
    super.seriesTotals,
  });

  factory AreaChartSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawPeak = json['peak'] as Map<String, dynamic>? ?? {};
    final rawSeriesTotals = json['series_totals'];
    final totals = <String, double>{};
    if (rawSeriesTotals is Map<String, dynamic>) {
      for (final entry in rawSeriesTotals.entries) {
        final v = entry.value;
        if (v is num) {
          totals[entry.key] = v.toDouble();
        }
      }
    }

    return AreaChartSummaryModel(
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      average: (json['average'] as num?)?.toDouble() ?? 0.0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      peak: AreaChartPeakModel.fromJson(rawPeak),
      seriesTotals: totals,
    );
  }
}

class AreaChartFiltersModel extends AreaChartFilters {
  const AreaChartFiltersModel({
    required super.startDate,
    required super.endDate,
    required super.groupBy,
    super.churchIds,
  });

  factory AreaChartFiltersModel.fromJson(Map<String, dynamic> json) {
    final rawIds = json['church_ids'] as List<dynamic>? ?? [];
    return AreaChartFiltersModel(
      startDate: json['start_date'] as String? ?? '',
      endDate: json['end_date'] as String? ?? '',
      groupBy: json['group_by'] as String? ?? 'month',
      churchIds: rawIds
          .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()))
          .whereType<int>()
          .toList(),
    );
  }
}

class AreaChartStatisticsModel extends AreaChartStatistics {
  const AreaChartStatisticsModel({
    required super.key,
    required super.title,
    required super.description,
    required super.chartType,
    required super.subtype,
    required super.xAxisKey,
    super.chartData,
    super.chartConfig,
    required super.summary,
    required super.filters,
  });

  factory AreaChartStatisticsModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['chart_data'] as List<dynamic>? ?? [];
    final rawConfig = json['chart_config'] as Map<String, dynamic>? ?? {};
    final parsedConfig = <String, AreaChartSeriesConfig>{};

    for (final entry in rawConfig.entries) {
      if (entry.value is Map<String, dynamic>) {
        parsedConfig[entry.key] = AreaChartSeriesConfigModel.fromJson(
          entry.key,
          entry.value as Map<String, dynamic>,
        );
      }
    }

    return AreaChartStatisticsModel(
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      chartType: json['chart_type'] as String? ?? 'area',
      subtype: json['subtype'] as String? ?? 'stacked',
      xAxisKey: json['x_axis_key'] as String? ?? 'date',
      chartData: rawData
          .whereType<Map<String, dynamic>>()
          .map(AreaChartPointModel.fromJson)
          .toList(),
      chartConfig: parsedConfig,
      summary: AreaChartSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>? ?? {},
      ),
      filters: AreaChartFiltersModel.fromJson(
        json['filters'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  static Map<String, AreaChartStatistics> mapFromJson(
    Map<String, dynamic> json,
  ) {
    final result = <String, AreaChartStatistics>{};
    for (final entry in json.entries) {
      if (entry.value is Map<String, dynamic>) {
        result[entry.key] = AreaChartStatisticsModel.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return result;
  }
}

class SystemStatisticsModel extends SystemStatistics {
  const SystemStatisticsModel({
    required super.members,
    required super.events,
    required super.incomes,
    required super.eventAttendance,
    required super.financial,
    super.areaCharts,
  });

  factory SystemStatisticsModel.fromJson(Map<String, dynamic> json) {
    final rawAreaCharts = json['area_charts'] as Map<String, dynamic>? ?? {};
    return SystemStatisticsModel(
      members: MemberStatisticsModel.fromJson(
        json['members'] as Map<String, dynamic>? ?? {},
      ),
      events: EventStatisticsModel.fromJson(
        json['events'] as Map<String, dynamic>? ?? {},
      ),
      incomes: IncomeStatisticsModel.fromJson(
        json['incomes'] as Map<String, dynamic>? ?? {},
      ),
      eventAttendance: EventAttendanceStatisticsModel.fromJson(
        json['event_attendance'] as Map<String, dynamic>? ?? {},
      ),
      financial: FinancialStatisticsModel.fromJson(
        json['financial'] as Map<String, dynamic>? ?? {},
      ),
      areaCharts: AreaChartStatisticsModel.mapFromJson(rawAreaCharts),
    );
  }
}

