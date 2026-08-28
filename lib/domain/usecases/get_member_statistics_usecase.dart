import 'package:injectable/injectable.dart';
import '../entities/member_statistics.dart';
import '../repositories/statistics_repository.dart';

@lazySingleton
class GetMemberStatisticsUseCase {
  final StatisticsRepository _repository;
  const GetMemberStatisticsUseCase(this._repository);

  Future<MemberStatistics> call() => _repository.getMemberStatistics();
}
