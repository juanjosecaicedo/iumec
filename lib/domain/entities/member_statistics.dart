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

class MemberStatistics {
  final int totalMembers;
  final int totalMembersCurrentMonth;
  final int totalMembersPreviousMonth;
  final double growthPercentage;
  final List<MemberGrowthPoint> chartData;

  const MemberStatistics({
    required this.totalMembers,
    required this.totalMembersCurrentMonth,
    required this.totalMembersPreviousMonth,
    required this.growthPercentage,
    this.chartData = const [],
  });
}
