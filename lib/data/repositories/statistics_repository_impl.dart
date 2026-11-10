import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/token_storage.dart';
import '../../domain/entities/member_statistics.dart';
import '../../domain/entities/system_statistics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../sources/remote/statistics_remote_data_source.dart';

@LazySingleton(as: StatisticsRepository)
class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsRemoteDataSource _remoteSource;
  final TokenStorage _tokenStorage;
  const StatisticsRepositoryImpl(this._remoteSource, this._tokenStorage);

  Future<String> _requireToken() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const ServerFailure('No hay una sesión activa.');
    }
    return token;
  }

  @override
  Future<MemberStatistics> getMemberStatistics() async {
    final token = await _requireToken();
    return _remoteSource.getStatistics(token);
  }

  @override
  Future<SystemStatistics> getSystemStatistics({
    int? churchId,
    int? year,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async {
    final token = await _requireToken();

    final shouldFetchCustomAreaCharts =
        startDate != null || endDate != null || groupBy != null;

    if (!shouldFetchCustomAreaCharts) {
      return _remoteSource.getSystemStatistics(
        token,
        churchId: churchId,
        year: year,
      );
    }

    final statsFuture = _remoteSource.getSystemStatistics(
      token,
      churchId: churchId,
      year: year,
    );

    final areaChartsFuture = _remoteSource
        .getAreaCharts(
          token,
          churchId: churchId,
          startDate: startDate,
          endDate: endDate,
          groupBy: groupBy,
        )
        .then<Map<String, AreaChartStatistics>?>((value) => value)
        .catchError((_) => null);

    final results = await Future.wait([statsFuture, areaChartsFuture]);
    final stats = results[0] as SystemStatistics;
    final customCharts = results[1] as Map<String, AreaChartStatistics>?;

    if (customCharts != null && customCharts.isNotEmpty) {
      return stats.copyWith(areaCharts: customCharts);
    }
    return stats;
  }

  @override
  Future<Map<String, AreaChartStatistics>> getAreaCharts({
    int? churchId,
    String? startDate,
    String? endDate,
    String? groupBy,
  }) async {
    final token = await _requireToken();
    return _remoteSource.getAreaCharts(
      token,
      churchId: churchId,
      startDate: startDate,
      endDate: endDate,
      groupBy: groupBy,
    );
  }
}
