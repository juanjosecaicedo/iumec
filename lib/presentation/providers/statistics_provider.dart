import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_statistics.dart';
import '../../domain/entities/system_statistics.dart';
import '../../domain/usecases/get_area_charts_usecase.dart';
import '../../domain/usecases/get_system_statistics_usecase.dart';

enum StatisticsStatus { idle, loading, loaded, error }

enum StatisticsPeriod {
  oneMonth('1M', 'Últimos 30 días'),
  threeMonths('3M', 'Últimos 3 meses'),
  sixMonths('6M', 'Últimos 6 meses'),
  oneYear('1A', 'Últimos 12 meses');

  final String shortLabel;
  final String fullLabel;
  const StatisticsPeriod(this.shortLabel, this.fullLabel);

  String get groupBy => switch (this) {
    StatisticsPeriod.oneMonth => 'day',
    StatisticsPeriod.threeMonths => 'week',
    StatisticsPeriod.sixMonths => 'month',
    StatisticsPeriod.oneYear => 'month',
  };

  ({String startDate, String endDate, String groupBy}) resolveRange([
    DateTime? referenceNow,
  ]) {
    final now = referenceNow ?? DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final DateTime start = switch (this) {
      StatisticsPeriod.oneMonth => end.subtract(const Duration(days: 29)),
      StatisticsPeriod.threeMonths => end.subtract(const Duration(days: 89)),
      StatisticsPeriod.sixMonths => DateTime(end.year, end.month - 5, 1),
      StatisticsPeriod.oneYear => DateTime(end.year, end.month - 11, 1),
    };
    return (
      startDate: _formatIsoDate(start),
      endDate: _formatIsoDate(end),
      groupBy: groupBy,
    );
  }

  static String _formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

@injectable
class StatisticsProvider extends ChangeNotifier {
  final GetSystemStatisticsUseCase _getSystemStatistics;
  final GetAreaChartsUseCase _getAreaCharts;

  StatisticsProvider(this._getSystemStatistics, this._getAreaCharts);

  StatisticsStatus _status = StatisticsStatus.idle;
  bool _isLoadingCharts = false;
  SystemStatistics? _systemStatistics;
  String? _errorMessage;
  StatisticsPeriod _selectedPeriod = StatisticsPeriod.sixMonths;
  int? _selectedChurchId;
  List<int> _authorizedChurchIds = const [];

  StatisticsStatus get status => _status;
  bool get isLoadingCharts => _isLoadingCharts;
  SystemStatistics? get systemStatistics => _systemStatistics;
  MemberStatistics? get statistics => _systemStatistics?.members;
  String? get errorMessage => _errorMessage;
  StatisticsPeriod get selectedPeriod => _selectedPeriod;
  int? get selectedChurchId => _selectedChurchId;
  List<int> get authorizedChurchIds => _authorizedChurchIds;

  Future<void> load() async {
    if (_status == StatisticsStatus.loading) return;
    _status = StatisticsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final range = _selectedPeriod.resolveRange();
      final result = await _getSystemStatistics(
        churchId: _selectedChurchId,
        startDate: range.startDate,
        endDate: range.endDate,
        groupBy: range.groupBy,
      );
      _systemStatistics = result;
      if (_selectedChurchId == null && result.scopedChurchIds.isNotEmpty) {
        _authorizedChurchIds = result.scopedChurchIds;
      }
      _status = StatisticsStatus.loaded;
    } on NetworkFailure catch (f) {
      _status = StatisticsStatus.error;
      _errorMessage = f.message;
    } on ServerFailure catch (f) {
      _status = StatisticsStatus.error;
      _errorMessage = f.message;
    } catch (_) {
      _status = StatisticsStatus.error;
      _errorMessage = 'Error inesperado. Intenta de nuevo.';
    } finally {
      notifyListeners();
    }
  }

  Future<void> setPeriod(StatisticsPeriod period) async {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;

    if (_systemStatistics == null) {
      await load();
      return;
    }

    _isLoadingCharts = true;
    notifyListeners();

    try {
      final range = period.resolveRange();
      final charts = await _getAreaCharts(
        churchId: _selectedChurchId,
        startDate: range.startDate,
        endDate: range.endDate,
        groupBy: range.groupBy,
      );
      if (charts.isNotEmpty && _systemStatistics != null) {
        _systemStatistics = _systemStatistics!.copyWith(areaCharts: charts);
      }
    } catch (_) {
      // Retain existing KPIs and charts if only range refresh fails.
    } finally {
      _isLoadingCharts = false;
      notifyListeners();
    }
  }

  Future<void> setChurchFilter(int? churchId) async {
    if (_selectedChurchId == churchId) return;
    _selectedChurchId = churchId;
    await load();
  }

  void reset() {
    _status = StatisticsStatus.idle;
    _isLoadingCharts = false;
    _systemStatistics = null;
    _errorMessage = null;
    _selectedPeriod = StatisticsPeriod.sixMonths;
    _selectedChurchId = null;
    _authorizedChurchIds = const [];
    notifyListeners();
  }
}
