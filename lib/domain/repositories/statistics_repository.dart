import '../entities/member_statistics.dart';

abstract class StatisticsRepository {
  Future<MemberStatistics> getMemberStatistics();
}
