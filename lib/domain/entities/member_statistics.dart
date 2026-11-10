class MemberGrowthPoint {
  final String month;
  final int members;
  final int newMembers;

  const MemberGrowthPoint({
    required this.month,
    required this.members,
    required this.newMembers,
  });
}

class MemberGrowthSummary {
  final int currentTotal;
  final int startingTotal;
  final int totalGrowth;
  final double growthPercentage;
  final double averageMonthlyGrowth;
  final String period;

  const MemberGrowthSummary({
    required this.currentTotal,
    required this.startingTotal,
    required this.totalGrowth,
    required this.growthPercentage,
    required this.averageMonthlyGrowth,
    required this.period,
  });
}

class MemberStatistics {
  final int totalMembers;
  final int totalMembersCurrentMonth;
  final int totalMembersPreviousMonth;
  final double growthPercentage;
  final List<MemberGrowthPoint> chartData;
  final MemberGrowthSummary? summary;

  const MemberStatistics({
    required this.totalMembers,
    required this.totalMembersCurrentMonth,
    required this.totalMembersPreviousMonth,
    required this.growthPercentage,
    this.chartData = const [],
    this.summary,
  });
}
