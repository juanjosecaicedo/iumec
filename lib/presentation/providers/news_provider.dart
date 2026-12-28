import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/news.dart';
import '../../domain/entities/news_page.dart';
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
  bool get isFiltered => _searchQuery.isNotEmpty || _selectedCategory != allFilter;
  bool get _isCategory => _selectedCategory != allFilter && _selectedCategory != savedFilter;

  static const allFilter = 'all';
  static const savedFilter = 'saved';

  /// The API's category keys, after "all" and what the member saved,
  /// which stay in sight on a phone.
  static const filters = [allFilter, savedFilter, 'announcement', 'event', 'campaign', 'testimony'];

  Future<NewsPage> _fetch(int page, int? memberId, String? documentNumber) => _getNewsPaged(
    GetNewsPagedParams(
      memberId: memberId,
      documentNumber: documentNumber,
      page: page,
      perPage: 15,
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
      category: _isCategory ? _selectedCategory : null,
      saved: _selectedCategory == savedFilter,
      sortBy: 'published_at',
      sortOrder: 'desc',
    ),
  );

  Future<void> loadFirst({int? memberId, String? documentNumber}) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _currentPage = 0;
    _lastPage = 1;
    _items = [];
    notifyListeners();

    try {
      final page = await _fetch(1, memberId, documentNumber);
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
      final page = await _fetch(_currentPage + 1, memberId, documentNumber);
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

  /// Reads the first page again without clearing the screen, and keeps the
  /// older entries already loaded. Errors stay quiet: what is shown still holds.
  /// Returns whether the feed changed.
  Future<bool> refreshLive({int? memberId, String? documentNumber}) async {
    if (_loading || _loadingMore || _currentPage == 0) return false;
    final asked = (_searchQuery, _selectedCategory);
    try {
      final page = await _fetch(1, memberId, documentNumber);
      if (_loading || _loadingMore || asked != (_searchQuery, _selectedCategory)) return false;
      final last = page.items.isEmpty ? -1 : _items.indexWhere((n) => n.id == page.items.last.id);
      if (_currentPage > 1 && last >= 0) {
        _items = [...page.items, ..._items.skip(last + 1)];
      } else {
        _items = page.items;
        _currentPage = page.currentPage;
      }
      _lastPage = page.lastPage;
      _total = page.total;
      _error = null;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void remove(int newsId) {
    _items = _items.where((n) => n.id != newsId).toList();
    notifyListeners();
  }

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
