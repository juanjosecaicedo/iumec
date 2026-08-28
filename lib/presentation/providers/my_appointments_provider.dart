import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/usecases/get_appointments_paged_usecase.dart';

@lazySingleton
class MyAppointmentsProvider extends ChangeNotifier {
  final GetAppointmentsPagedUseCase _getAppointments;

  MyAppointmentsProvider(this._getAppointments);

  List<Appointment> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  List<Appointment> get items => _items;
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
      final page = await _getAppointments(
        GetAppointmentsPagedParams(memberId: memberId, page: 1),
      );
      _items = page.items;
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar las citas.';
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
      final page = await _getAppointments(
        GetAppointmentsPagedParams(
          memberId: memberId,
          page: _currentPage + 1,
        ),
      );
      _items = [..._items, ...page.items];
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar más citas.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh(int memberId) => loadFirst(memberId);

  void replaceAppointment(Appointment updated) {
    _items = _items
        .map((a) => a.id == updated.id ? updated : a)
        .toList();
    notifyListeners();
  }

  void removeAppointment(int id) {
    _items = _items.where((a) => a.id != id).toList();
    notifyListeners();
  }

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
