import 'member_statistics.dart';

class EventMonthPoint {
  final String month;
  final int events;

  const EventMonthPoint({required this.month, required this.events});
}

class EventsChartSummary {
  final int totalEvents;
  final double averagePerMonth;
  final String? mostActiveMonth;
  final String? leastActiveMonth;
  final int year;

  const EventsChartSummary({
    required this.totalEvents,
    required this.averagePerMonth,
    this.mostActiveMonth,
    this.leastActiveMonth,
    required this.year,
  });
}

class EventStatistics {
  final int eventsOfMonth;
  final int totalEventsCurrentMonth;
  final int totalEventsPreviousMonth;
  final double growthPercentage;
  final int completedEvents;
  final int upcomingEventsThisWeek;
  final int totalAttendance;
  final double averageAttendancePerEvent;
  final int attendanceRate;
  final List<EventMonthPoint> chartData;
  final EventsChartSummary? summary;

  const EventStatistics({
    required this.eventsOfMonth,
    required this.totalEventsCurrentMonth,
    required this.totalEventsPreviousMonth,
    required this.growthPercentage,
    required this.completedEvents,
    required this.upcomingEventsThisWeek,
    required this.totalAttendance,
    required this.averageAttendancePerEvent,
    required this.attendanceRate,
    this.chartData = const [],
    this.summary,
  });
}

class IncomeStatistics {
  final double totalIncomesCurrentMonth;
  final double totalIncomesPreviousMonth;
  final double growthPercentage;
  final double totalWeek;
  final String totalMonth;
  final String totalYear;
  final double vsPreviousMonth;

  const IncomeStatistics({
    required this.totalIncomesCurrentMonth,
    required this.totalIncomesPreviousMonth,
    required this.growthPercentage,
    required this.totalWeek,
    required this.totalMonth,
    required this.totalYear,
    required this.vsPreviousMonth,
  });
}

class ServiceAttendanceStat {
  final String service;
  final int attendees;

  const ServiceAttendanceStat({required this.service, required this.attendees});
}

class EventAttendanceStatistics {
  final double overallAverageAttendance;
  final double currentMonthAverageAttendance;
  final double previousMonthAverageAttendance;
  final double growthPercentage;
  final int eventsByMonth;
  final int eventsByDateRange;
  final int activeMembers;
  final List<ServiceAttendanceStat> weeklyAttendanceStats;

  const EventAttendanceStatistics({
    required this.overallAverageAttendance,
    required this.currentMonthAverageAttendance,
    required this.previousMonthAverageAttendance,
    required this.growthPercentage,
    required this.eventsByMonth,
    required this.eventsByDateRange,
    required this.activeMembers,
    this.weeklyAttendanceStats = const [],
  });
}

class MonthlyFinancialPoint {
  final String month;
  final double incomes;
  final double expenses;
  final String difference;
  final bool isProfit;

  const MonthlyFinancialPoint({
    required this.month,
    required this.incomes,
    required this.expenses,
    required this.difference,
    required this.isProfit,
  });
}

class DonationCategoryStat {
  final String category;
  final double amount;
  final double percentage;
  final int donationCount;
  final int campaignCount;
  final String? fill;

  const DonationCategoryStat({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.donationCount,
    required this.campaignCount,
    this.fill,
  });
}

class DonationLegendItem {
  final String name;
  final String? color;
  final String percentage;
  final String amount;

  const DonationLegendItem({
    required this.name,
    this.color,
    required this.percentage,
    required this.amount,
  });
}

class DonationSummary {
  final String total;
  final int categoriesCount;
  final int totalDonations;
  final int totalCampaigns;

  const DonationSummary({
    required this.total,
    required this.categoriesCount,
    required this.totalDonations,
    required this.totalCampaigns,
  });
}

class DonationTypesBreakdown {
  final List<DonationCategoryStat> tooltipData;
  final List<DonationLegendItem> legend;
  final DonationSummary summary;

  const DonationTypesBreakdown({
    this.tooltipData = const [],
    this.legend = const [],
    required this.summary,
  });
}

class FinancialStatistics {
  final int year;
  final List<MonthlyFinancialPoint> incomeVsExpenses;
  final DonationTypesBreakdown donationTypes;

  const FinancialStatistics({
    required this.year,
    this.incomeVsExpenses = const [],
    required this.donationTypes,
  });
}

class AreaChartPoint {
  final String date;
  final String period;
  final Map<String, double> values;

  const AreaChartPoint({
    required this.date,
    required this.period,
    this.values = const {},
  });

  double valueOf(String key) => values[key] ?? 0.0;
}

class AreaChartSeriesConfig {
  final String key;
  final String label;
  final String color;

  const AreaChartSeriesConfig({
    required this.key,
    required this.label,
    required this.color,
  });
}

class AreaChartPeak {
  final String? date;
  final double value;

  const AreaChartPeak({this.date, required this.value});
}

class AreaChartSummary {
  final double total;
  final double average;
  final double growthPercentage;
  final AreaChartPeak peak;
  final Map<String, double> seriesTotals;

  const AreaChartSummary({
    required this.total,
    required this.average,
    required this.growthPercentage,
    required this.peak,
    this.seriesTotals = const {},
  });

  double totalOf(String key) => seriesTotals[key] ?? 0.0;
}

class AreaChartFilters {
  final String startDate;
  final String endDate;
  final String groupBy;
  final List<int> churchIds;

  const AreaChartFilters({
    required this.startDate,
    required this.endDate,
    required this.groupBy,
    this.churchIds = const [],
  });
}

class AreaChartStatistics {
  final String key;
  final String title;
  final String description;
  final String chartType;
  final String subtype;
  final String xAxisKey;
  final List<AreaChartPoint> chartData;
  final Map<String, AreaChartSeriesConfig> chartConfig;
  final AreaChartSummary summary;
  final AreaChartFilters filters;

  const AreaChartStatistics({
    required this.key,
    required this.title,
    required this.description,
    required this.chartType,
    required this.subtype,
    required this.xAxisKey,
    this.chartData = const [],
    this.chartConfig = const {},
    required this.summary,
    required this.filters,
  });
}

class SystemStatistics {
  final MemberStatistics members;
  final EventStatistics events;
  final IncomeStatistics incomes;
  final EventAttendanceStatistics eventAttendance;
  final FinancialStatistics financial;
  final Map<String, AreaChartStatistics> areaCharts;

  const SystemStatistics({
    required this.members,
    required this.events,
    required this.incomes,
    required this.eventAttendance,
    required this.financial,
    this.areaCharts = const {},
  });

  AreaChartStatistics? chart(String key) => areaCharts[key];

  List<int> get scopedChurchIds {
    for (final chart in areaCharts.values) {
      if (chart.filters.churchIds.isNotEmpty) {
        return chart.filters.churchIds;
      }
    }
    return const [];
  }

  SystemStatistics copyWith({
    MemberStatistics? members,
    EventStatistics? events,
    IncomeStatistics? incomes,
    EventAttendanceStatistics? eventAttendance,
    FinancialStatistics? financial,
    Map<String, AreaChartStatistics>? areaCharts,
  }) {
    return SystemStatistics(
      members: members ?? this.members,
      events: events ?? this.events,
      incomes: incomes ?? this.incomes,
      eventAttendance: eventAttendance ?? this.eventAttendance,
      financial: financial ?? this.financial,
      areaCharts: areaCharts ?? this.areaCharts,
    );
  }
}

