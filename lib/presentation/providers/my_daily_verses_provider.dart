import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/my_daily_verse.dart';
import '../../domain/usecases/get_my_daily_verses_usecase.dart';
import 'safe_notifier_mixin.dart';

enum MyDailyVersesFilter { all, published, pending }

/// The member's own daily verse publications with their statistics.
@injectable
class MyDailyVersesProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetMyDailyVersesUseCase _getMine;

  MyDailyVersesProvider(this._getMine);

  final List<MyDailyVerse> _items = [];
  MyDailyVersesTotals _totals = const MyDailyVersesTotals();
  MyDailyVersesFilter _filter = MyDailyVersesFilter.all;
  int? _memberId;
  String? _documentNumber;
  int _page = 0;
  bool _hasMore = false;
  bool _loading = false;
  String? _error;

  MyDailyVersesTotals get totals => _totals;
  MyDailyVersesFilter get filter => _filter;
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  String? get error => _error;
  bool get isEmpty => !_loading && _items.isEmpty;

  List<MyDailyVerse> get items => switch (_filter) {
        MyDailyVersesFilter.all => List.unmodifiable(_items),
        MyDailyVersesFilter.published => _items.where((i) => i.isPublished).toList(),
        MyDailyVersesFilter.pending => _items.where((i) => !i.isPublished).toList(),
      };

  void setFilter(MyDailyVersesFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> load({int? memberId, String? documentNumber}) {
    _memberId = memberId;
    _documentNumber = documentNumber;
    _items.clear();
    _page = 0;
    return loadMore();
  }

  Future<void> loadMore() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _getMine(
        memberId: _memberId,
        documentNumber: _documentNumber,
        page: _page + 1,
      );
      _items.addAll(page.items);
      _totals = page.totals;
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } on Failure catch (f) {
      _error = f.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
