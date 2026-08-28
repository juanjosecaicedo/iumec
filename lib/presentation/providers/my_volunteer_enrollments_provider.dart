import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/volunteer_enrollment.dart';
import '../../domain/usecases/cancel_volunteer_enrollment_usecase.dart';
import '../../domain/usecases/get_volunteer_enrollments_paged_usecase.dart';

@lazySingleton
class MyVolunteerEnrollmentsProvider extends ChangeNotifier {
  final GetVolunteerEnrollmentsPagedUseCase _getEnrollments;
  final CancelVolunteerEnrollmentUseCase _cancel;

  MyVolunteerEnrollmentsProvider(this._getEnrollments, this._cancel);

  List<VolunteerEnrollment> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _loadingMore = false;
  bool _cancelling = false;
  String? _error;

  List<VolunteerEnrollment> get items => _items;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get cancelling => _cancelling;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;
  bool get isEmpty => !_loading && _error == null && _items.isEmpty;

  bool get hasAnyActiveEnrollment => _items.any((e) => e.isActive);

  bool hasActiveEnrollmentFor(int opportunityId) => _items.any(
    (e) => e.isActive && e.opportunityId == opportunityId,
  );

  Future<void> loadFirst(int memberId) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    notifyListeners();
    try {
      final page = await _getEnrollments(
        GetVolunteerEnrollmentsPagedParams(memberId: memberId, page: 1),
      );
      _items = page.items;
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar tus vinculaciones.';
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
      final page = await _getEnrollments(
        GetVolunteerEnrollmentsPagedParams(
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
      _error = 'Error inesperado al cargar más vinculaciones.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh(int memberId) => loadFirst(memberId);

  Future<bool> cancel({required int id, required int memberId}) async {
    _cancelling = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await _cancel(id: id, memberId: memberId);
      _items = _items.map((e) => e.id == id ? updated : e).toList();
      return true;
    } on ForbiddenFailure catch (f) {
      _error = f.message;
    } on ValidationFailure catch (f) {
      _error = f.message;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cancelar la vinculación.';
    } finally {
      _cancelling = false;
      notifyListeners();
    }
    return false;
  }

  void reset() {
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    _loading = false;
    _loadingMore = false;
    _cancelling = false;
    _error = null;
    notifyListeners();
  }
}
