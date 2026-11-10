import '../../domain/entities/member_statistics.dart';

class MemberGrowthPointModel extends MemberGrowthPoint {
  const MemberGrowthPointModel({
    required super.month,
    required super.members,
    required super.newMembers,
  });

  factory MemberGrowthPointModel.fromJson(Map<String, dynamic> json) {
    return MemberGrowthPointModel(
      month: json['month'] as String? ?? '',
      members: (json['members'] as num?)?.toInt() ?? 0,
      newMembers: (json['new_members'] as num?)?.toInt() ?? 0,
    );
  }
}

class MemberGrowthSummaryModel extends MemberGrowthSummary {
  const MemberGrowthSummaryModel({
    required super.currentTotal,
    required super.startingTotal,
    required super.totalGrowth,
    required super.growthPercentage,
    required super.averageMonthlyGrowth,
    required super.period,
  });

  factory MemberGrowthSummaryModel.fromJson(Map<String, dynamic> json) {
    return MemberGrowthSummaryModel(
      currentTotal: (json['current_total'] as num?)?.toInt() ?? 0,
      startingTotal: (json['starting_total'] as num?)?.toInt() ?? 0,
      totalGrowth: (json['total_growth'] as num?)?.toInt() ?? 0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      averageMonthlyGrowth:
          (json['average_monthly_growth'] as num?)?.toDouble() ?? 0.0,
      period: json['period'] as String? ?? '',
    );
  }
}

class MemberStatisticsModel extends MemberStatistics {
  const MemberStatisticsModel({
    required super.totalMembers,
    required super.totalMembersCurrentMonth,
    required super.totalMembersPreviousMonth,
    required super.growthPercentage,
    super.chartData,
    super.summary,
  });

  factory MemberStatisticsModel.fromJson(Map<String, dynamic> json) {
    final chartWrapper =
        json['member_growth_chart_data'] as Map<String, dynamic>?;
    final rawChart = chartWrapper?['chart_data'] as List<dynamic>? ?? [];
    final rawSummary = chartWrapper?['summary'] as Map<String, dynamic>?;
    return MemberStatisticsModel(
      totalMembers: (json['total_members'] as num?)?.toInt() ?? 0,
      totalMembersCurrentMonth:
          (json['total_members_current_month'] as num?)?.toInt() ?? 0,
      totalMembersPreviousMonth:
          (json['total_members_previous_month'] as num?)?.toInt() ?? 0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
      chartData: rawChart
          .whereType<Map<String, dynamic>>()
          .map(MemberGrowthPointModel.fromJson)
          .toList(),
      summary: rawSummary != null
          ? MemberGrowthSummaryModel.fromJson(rawSummary)
          : null,
    );
  }
}
