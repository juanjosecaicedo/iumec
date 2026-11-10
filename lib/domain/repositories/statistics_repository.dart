import '../entities/member_statistics.dart';
import '../entities/system_statistics.dart';

abstract class StatisticsRepository {
  Future<MemberStatistics> getMemberStatistics();

  Future<SystemStatistics> getSystemStatistics({
    int? churchId,
    int? year,
    String? startDate,
    String? endDate,
    String? groupBy,
  });

  Future<Map<String, AreaChartStatistics>> getAreaCharts({
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  });
}
