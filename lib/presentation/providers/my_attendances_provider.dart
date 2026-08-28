import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/usecases/get_attendances_paged_usecase.dart';

@lazySingleton
class MyAttendancesProvider extends ChangeNotifier {
  final GetAttendancesPagedUseCase _getAttendances;

  MyAttendancesProvider(this._getAttendances);

  List<Attendance> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  List<Attendance> get items => _items;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;
  bool get isEmpty => !_loading && _error == null && _items.isEmpty;

  Future<void> loadFirst(int memberId) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    notifyListeners();
    try {
      final page = await _getAttendances(
        GetAttendancesPagedParams(memberId: memberId, page: 1),
      );
      _items = page.items;
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar el historial de asistencia.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore(int memberId) async {
    if (_loadingMore || !hasMore) return;
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _getAttendances(
        GetAttendancesPagedParams(memberId: memberId, page: _currentPage + 1),
      );
      _items = [..._items, ...page.items];
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar más asistencias.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh(int memberId) => loadFirst(memberId);

  void reset() {
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    _loading = false;
    _loadingMore = false;
    _error = null;
    notifyListeners();
  }
}
