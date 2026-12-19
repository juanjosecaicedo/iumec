import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/create_prayer_request_params.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/usecases/create_prayer_request_usecase.dart';
import '../../domain/usecases/get_prayer_requests_usecase.dart';
import '../../domain/usecases/mark_prayer_answered_usecase.dart';
import '../../domain/usecases/archive_prayer_request_usecase.dart';
import '../../domain/usecases/renew_prayer_request_usecase.dart';
import '../../domain/usecases/toggle_pray_usecase.dart';

@lazySingleton
class PrayerRequestsProvider extends ChangeNotifier {
  final GetPrayerRequestsUseCase _getRequests;
  final CreatePrayerRequestUseCase _createRequest;
  final TogglePrayUseCase _togglePray;
  final MarkPrayerAnsweredUseCase _markAnswered;
  final RenewPrayerRequestUseCase _renew;
  final ArchivePrayerRequestUseCase _archive;

  PrayerRequestsProvider(
    this._getRequests,
    this._createRequest,
    this._togglePray,
    this._markAnswered,
    this._renew,
    this._archive,
  );

  List<PrayerRequest> _wallItems = [];
  int _wallPage = 0;
  int _wallLastPage = 1;
  bool _wallLoading = false;
  bool _wallLoadingMore = false;
  String? _wallError;

  List<PrayerRequest> _myItems = [];
  int _myPage = 0;
  int _myLastPage = 1;
  bool _myLoading = false;
  bool _myLoadingMore = false;
  String? _myError;

  String? _statusFilter;
  String? _categoryFilter;
  bool _submitting = false;
  String? _actionError;
  final Set<int> _togglingIds = {};

  List<PrayerRequest> get wallItems => _wallItems;
  bool get wallLoading => _wallLoading;
  bool get wallLoadingMore => _wallLoadingMore;
  String? get wallError => _wallError;
  bool get wallHasMore => _wallPage < _wallLastPage;

  List<PrayerRequest> get myItems => _myItems;
  bool get myLoading => _myLoading;
  bool get myLoadingMore => _myLoadingMore;
  String? get myError => _myError;
  bool get myHasMore => _myPage < _myLastPage;

  String? get statusFilter => _statusFilter;
  String? get categoryFilter => _categoryFilter;
  bool get submitting => _submitting;
  String? get actionError => _actionError;
  bool isToggling(int id) => _togglingIds.contains(id);

  Future<void> loadWall(int memberId, {String? status, String? category}) async {
    if (_wallLoading) return;
    _statusFilter = status;
    _categoryFilter = category;
    _wallLoading = true;
    _wallError = null;
    notifyListeners();
    try {
      final page = await _getRequests(
        GetPrayerRequestsParams(
          memberId: memberId,
          status: _statusFilter,
          category: _categoryFilter,
          page: 1,
        ),
      );
      _wallItems = page.items;
      _wallPage = page.currentPage;
      _wallLastPage = page.lastPage;
    } on Failure catch (f) {
      _wallError = f.message;
    } catch (_) {
      _wallError = 'Error inesperado al cargar el muro de oración.';
    } finally {
      _wallLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreWall(int memberId) async {
    if (_wallLoadingMore || !wallHasMore) return;
    _wallLoadingMore = true;
    notifyListeners();
    try {
      final page = await _getRequests(
        GetPrayerRequestsParams(
          memberId: memberId,
          status: _statusFilter,
          category: _categoryFilter,
          page: _wallPage + 1,
        ),
      );
      _wallItems = [..._wallItems, ...page.items];
      _wallPage = page.currentPage;
      _wallLastPage = page.lastPage;
    } on Failure catch (f) {
      _wallError = f.message;
    } catch (_) {
      _wallError = 'Error inesperado al cargar más peticiones.';
    } finally {
      _wallLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadMine(int memberId) async {
    if (_myLoading) return;
    _myLoading = true;
    _myError = null;
    notifyListeners();
    try {
      final page = await _getRequests(
        GetPrayerRequestsParams(memberId: memberId, mine: true, page: 1),
      );
      _myItems = page.items;
      _myPage = page.currentPage;
      _myLastPage = page.lastPage;
    } on Failure catch (f) {
      _myError = f.message;
    } catch (_) {
      _myError = 'Error inesperado al cargar tus peticiones.';
    } finally {
      _myLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMine(int memberId) async {
    if (_myLoadingMore || !myHasMore) return;
    _myLoadingMore = true;
    notifyListeners();
    try {
      final page = await _getRequests(
        GetPrayerRequestsParams(
          memberId: memberId,
          mine: true,
          page: _myPage + 1,
        ),
      );
      _myItems = [..._myItems, ...page.items];
      _myPage = page.currentPage;
      _myLastPage = page.lastPage;
    } on Failure catch (f) {
      _myError = f.message;
    } catch (_) {
      _myError = 'Error inesperado al cargar más peticiones.';
    } finally {
      _myLoadingMore = false;
      notifyListeners();
    }
  }

  Future<PrayerRequest?> createRequest(CreatePrayerRequestParams params) async {
    if (_submitting) return null;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final created = await _createRequest(params);
      _myItems = [created, ..._myItems];
      if (!created.isPastoralOnly) {
        _wallItems = [created, ..._wallItems];
      }
      return created;
    } on Failure catch (f) {
      _actionError = f.message;
      return null;
    } catch (_) {
      _actionError = 'No se pudo enviar tu petición.';
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> togglePray({required int id, required int memberId}) async {
    if (_togglingIds.contains(id)) return false;
    _togglingIds.add(id);
    _actionError = null;
    notifyListeners();
    try {
      final updated = await _togglePray(id: id, memberId: memberId);
      _replaceItem(updated);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo registrar tu oración.';
      return false;
    } finally {
      _togglingIds.remove(id);
      notifyListeners();
    }
  }

  Future<bool> markAnswered({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  }) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final updated = await _markAnswered(
        id: id,
        memberId: memberId,
        answeredNote: answeredNote,
        shareAsTestimony: shareAsTestimony,
        testimonyAnonymous: testimonyAnonymous,
      );
      _replaceItem(updated);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo marcar como respondida.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  /// The author confirms the request is still current.
  Future<bool> renew({required int id, required int memberId}) =>
      _runOnItem(() => _renew(id, memberId), 'No se pudo renovar la petición.');

  /// The author takes the request off the wall.
  Future<bool> archive({required int id, required int memberId}) =>
      _runOnItem(() => _archive(id, memberId), 'No se pudo archivar la petición.');

  PrayerRequest? findById(int id) {
    for (final item in [..._wallItems, ..._myItems]) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Keeps the lists in step with a request changed elsewhere (detail screen).
  void applyUpdate(PrayerRequest updated) {
    _replaceItem(updated);
    notifyListeners();
  }

  Future<bool> _runOnItem(Future<PrayerRequest> Function() action, String fallback) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      _replaceItem(await action());
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = fallback;
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  void _replaceItem(PrayerRequest updated) {
    _wallItems = [
      for (final item in _wallItems) item.id == updated.id ? updated : item,
    ];
    _myItems = [
      for (final item in _myItems) item.id == updated.id ? updated : item,
    ];
  }

  void reset() {
    _wallItems = [];
    _myItems = [];
    _wallPage = 0;
    _wallLastPage = 1;
    _myPage = 0;
    _myLastPage = 1;
    _wallError = null;
    _myError = null;
    _actionError = null;
    _statusFilter = null;
    _categoryFilter = null;
    _togglingIds.clear();
    notifyListeners();
  }
}
