import 'package:injectable/injectable.dart';
import '../entities/system_statistics.dart';
import '../repositories/statistics_repository.dart';

@lazySingleton
class GetSystemStatisticsUseCase {
  final StatisticsRepository _repository;
  const GetSystemStatisticsUseCase(this._repository);

  Future<SystemStatistics> call({
    int? churchId,
    int? year,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) =>
      _repository.getSystemStatistics(
        churchId: churchId,
        year: year,
        startDate: startDate,
        endDate: endDate,
        groupBy: groupBy,
      );
}

