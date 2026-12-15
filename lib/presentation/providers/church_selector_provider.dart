import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/church.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';

@injectable
class ChurchSelectorProvider extends ChangeNotifier {
  final GetChurchesPagedUseCase _getChurchesPaged;

  ChurchSelectorProvider(this._getChurchesPaged);

  final List<Church> _churches = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 0;
  int _lastPage = 1;
  String _searchQuery = '';
  int _total = 0;

  List<Church> get churches => List.unmodifiable(_churches);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;

  /// How many churches match the current search on the server, loaded or not.
  int get total => _total > _churches.length ? _total : _churches.length;

  Future<void> initialize() async {
    _churches.clear();
    _currentPage = 0;
    _lastPage = 1;
    _searchQuery = '';
    _error = null;
    await _fetchPage(1);
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (_searchQuery == trimmed) return;
    _searchQuery = trimmed;
    _churches.clear();
    _currentPage = 0;
    _lastPage = 1;
    _error = null;
    await _fetchPage(1);
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;
    await _fetchPage(_currentPage + 1);
  }

  /// Loads the remaining pages, for views that need every church at once
  /// (the map, sorting by distance, today's services).
  Future<void> loadAll() async {
    while (hasMore && _error == null && !_isLoading && !_isLoadingMore) {
      await _fetchPage(_currentPage + 1);
    }
  }

  Future<void> retry() async {
    _error = null;
    await _fetchPage(_currentPage == 0 ? 1 : _currentPage + 1);
  }

  Future<void> _fetchPage(int page) async {
    if (page == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    try {
      final result = await _getChurchesPaged(
        GetChurchesPagedParams(
          page: page,
          search: _searchQuery.isEmpty ? null : _searchQuery,
        ),
      );
      _churches.addAll(result.items);
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _total = result.total;
      _error = null;
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar las iglesias';
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
