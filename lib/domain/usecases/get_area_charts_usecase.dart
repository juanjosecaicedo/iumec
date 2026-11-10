import 'package:injectable/injectable.dart';
import '../entities/system_statistics.dart';
import '../repositories/statistics_repository.dart';

@lazySingleton
class GetAreaChartsUseCase {
  final StatisticsRepository _repository;
  const GetAreaChartsUseCase(this._repository);

  Future<Map<String, AreaChartStatistics>> call({
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) =>
      _repository.getAreaCharts(
        churchId: churchId,
        startDate: startDate,
        endDate: endDate,
        groupBy: groupBy,
      );
}

