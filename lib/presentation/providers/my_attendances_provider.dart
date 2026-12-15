import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_summary.dart';
import '../../domain/usecases/get_attendance_summary_usecase.dart';
import '../../domain/usecases/get_attendances_paged_usecase.dart';

@lazySingleton
class MyAttendancesProvider extends ChangeNotifier {
  final GetAttendancesPagedUseCase _getAttendances;
  final GetAttendanceSummaryUseCase _getSummary;

  MyAttendancesProvider(this._getAttendances, this._getSummary);

  List<Attendance> _items = [];
  AttendanceSummary? _summary;
  int _currentPage = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  List<Attendance> get items => _items;
  AttendanceSummary? get summary => _summary;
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
      final results = await Future.wait([
        _getAttendances(GetAttendancesPagedParams(memberId: memberId, page: 1)),
        _getSummary(memberId: memberId).then<AttendanceSummary?>((v) => v).catchError((_) => null),
      ]);
      final page = results[0] as dynamic;
      _items = page.items as List<Attendance>;
      _currentPage = page.currentPage as int;
      _lastPage = page.lastPage as int;
      _summary = results[1] as AttendanceSummary?;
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

  /// Loads older pages until the history reaches back to [from] (the calendar
  /// shows whole months). Assumes the API returns newest first.
  Future<void> loadUntil(int memberId, DateTime from) async {
    while (hasMore &&
        !_loading &&
        !_loadingMore &&
        _error == null &&
        (_items.isEmpty || !_items.last.date.toLocal().isBefore(from))) {
      await loadMore(memberId);
    }
  }

  void reset() {
    _items = [];
    _summary = null;
    _currentPage = 0;
    _lastPage = 1;
    _loading = false;
    _loadingMore = false;
    _error = null;
    notifyListeners();
  }
}
