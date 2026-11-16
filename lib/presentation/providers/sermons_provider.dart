import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/sermon.dart';
import '../../domain/usecases/get_sermon_detail_usecase.dart';
import '../../domain/usecases/get_sermon_series_usecase.dart';
import '../../domain/usecases/get_sermons_usecase.dart';

@lazySingleton
class SermonsProvider extends ChangeNotifier {
  final GetSermonSeriesUseCase _getSeries;
  final GetSermonsUseCase _getSermons;
  final GetSermonDetailUseCase _getDetail;

  SermonsProvider(this._getSeries, this._getSermons, this._getDetail);

  List<SermonSeries> _series = [];
  List<Sermon> _sermons = [];
  int? _selectedSeriesId;
  bool _loading = false;
  String? _error;

  Sermon? _selectedSermon;
  bool _detailLoading = false;
  String? _detailError;

  List<SermonSeries> get series => _series;
  List<Sermon> get sermons => _sermons;
  int? get selectedSeriesId => _selectedSeriesId;
  bool get loading => _loading;
  String? get error => _error;

  Sermon? get selectedSermon => _selectedSermon;
  bool get detailLoading => _detailLoading;
  String? get detailError => _detailError;

  Future<void> load(int memberId, {int? seriesId}) async {
    if (_loading) return;
    _selectedSeriesId = seriesId;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _getSeries(memberId: memberId),
        _getSermons(memberId: memberId, seriesId: _selectedSeriesId),
      ]);
      _series = results[0] as List<SermonSeries>;
      _sermons = (results[1] as SermonPage).items;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar las prédicas.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadDetail({
    required int sermonId,
    required int memberId,
  }) async {
    _detailLoading = true;
    _detailError = null;
    notifyListeners();
    try {
      _selectedSermon = await _getDetail(
        sermonId: sermonId,
        memberId: memberId,
      );
    } on Failure catch (f) {
      _detailError = f.message;
    } catch (_) {
      _detailError = 'Error inesperado al cargar la prédica.';
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }
}
