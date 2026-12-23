import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/news.dart';
import '../../domain/usecases/get_news_paged_usecase.dart';

@lazySingleton
class NewsProvider extends ChangeNotifier {
  final GetNewsPagedUseCase _getNewsPaged;

  NewsProvider(this._getNewsPaged);

  List<News> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  String _searchQuery = '';
  String _selectedCategory = allFilter;

  List<News> get items => _items;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;
  bool get isEmpty => !_loading && _error == null && _items.isEmpty;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get _isCategory => _selectedCategory != allFilter && _selectedCategory != savedFilter;

  static const allFilter = 'all';
  static const savedFilter = 'saved';

  /// The API's category keys, after "all" and what the member saved,
  /// which stay in sight on a phone.
  static const filters = [allFilter, savedFilter, 'announcement', 'event', 'campaign', 'testimony'];

  Future<void> loadFirst({int? memberId, String? documentNumber}) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _currentPage = 0;
    _lastPage = 1;
    _items = [];
    notifyListeners();

    try {
      final page = await _getNewsPaged(
        GetNewsPagedParams(
          memberId: memberId,
          documentNumber: documentNumber,
          page: 1,
          perPage: 15,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          category: _isCategory ? _selectedCategory : null,
          saved: _selectedCategory == savedFilter,
          sortBy: 'published_at',
          sortOrder: 'desc',
        ),
      );
      _items = page.items;
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      _total = page.total;
    } on Failure catch (f) {
      _error = f.message;
    } catch (e) {
      _error = 'Error inesperado al cargar las noticias.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore({int? memberId, String? documentNumber}) async {
    if (_loadingMore || !hasMore || _loading) return;
    _loadingMore = true;
    notifyListeners();

    try {
      final page = await _getNewsPaged(
        GetNewsPagedParams(
          memberId: memberId,
          documentNumber: documentNumber,
          page: _currentPage + 1,
          perPage: 15,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          category: _isCategory ? _selectedCategory : null,
          saved: _selectedCategory == savedFilter,
          sortBy: 'published_at',
          sortOrder: 'desc',
        ),
      );
      _items = [..._items, ...page.items];
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      _total = page.total;
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error al cargar más noticias.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh({int? memberId, String? documentNumber}) =>
      loadFirst(memberId: memberId, documentNumber: documentNumber);

  void setSearchQuery(
    String query, {
    int? memberId,
    String? documentNumber,
  }) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    loadFirst(memberId: memberId, documentNumber: documentNumber);
  }

  void setCategory(
    String category, {
    int? memberId,
    String? documentNumber,
  }) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    loadFirst(memberId: memberId, documentNumber: documentNumber);
  }

  void reset() {
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    _total = 0;
    _loading = false;
    _loadingMore = false;
    _error = null;
    _searchQuery = '';
    _selectedCategory = allFilter;
    notifyListeners();
  }
}
