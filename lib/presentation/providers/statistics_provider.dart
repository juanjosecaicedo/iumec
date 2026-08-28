import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_statistics.dart';
import '../../domain/usecases/get_member_statistics_usecase.dart';

enum StatisticsStatus { idle, loading, loaded, error }

@injectable
class StatisticsProvider extends ChangeNotifier {
  final GetMemberStatisticsUseCase _getMemberStatistics;
  StatisticsProvider(this._getMemberStatistics);

  StatisticsStatus _status = StatisticsStatus.idle;
  MemberStatistics? _statistics;
  String? _errorMessage;

  StatisticsStatus get status => _status;
  MemberStatistics? get statistics => _statistics;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    if (_status == StatisticsStatus.loading) return;
    _status = StatisticsStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _statistics = await _getMemberStatistics();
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

  void reset() {
    _status = StatisticsStatus.idle;
    _statistics = null;
    _errorMessage = null;
    notifyListeners();
  }
}
