import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_song.dart';
import '../../domain/entities/worship_song_facets.dart';
import '../../domain/entities/worship_song_filters.dart';
import '../../domain/entities/worship_song_folder.dart';
import '../../domain/usecases/copy_worship_song_usecase.dart';
import '../../domain/usecases/get_worship_song_facets_usecase.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/usecases/delete_worship_song_folder_usecase.dart';
import '../../domain/usecases/get_worship_song_folders_usecase.dart';
import '../../domain/usecases/import_worship_songs_usecase.dart';
import '../../domain/usecases/save_worship_song_folder_usecase.dart';
import '../../domain/usecases/get_worship_song_usecase.dart';
import '../../domain/usecases/get_worship_songs_usecase.dart';
import '../../domain/usecases/save_worship_song_usecase.dart';
import '../../domain/usecases/set_worship_song_favorite_usecase.dart';
import 'safe_notifier_mixin.dart';

enum SongCopyResult { copied, alreadyThere, failed }

/// The three lists of the Songs tab: the church's library, the songs the member
/// saved and the songs other churches shared.
enum SongLibrary { own, saved, shared }

/// The song library of the church ("own") and of other churches ("shared").
@lazySingleton
class WorshipSongsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipSongsUseCase _getSongs;
  final GetWorshipSongUseCase _getSong;
  final CopyWorshipSongUseCase _copy;
  final SaveWorshipSongUseCase _save;
  final GetWorshipSongFacetsUseCase _getFacets;
  final SetWorshipSongFavoriteUseCase _setFavorite;
  final GetWorshipSongFoldersUseCase _getFolders;
  final SaveWorshipSongFolderUseCase _saveFolder;
  final DeleteWorshipSongFolderUseCase _deleteFolder;
  final ImportWorshipSongsUseCase _import;

  WorshipSongsProvider(
    this._getSongs,
    this._getSong,
    this._copy,
    this._save,
    this._getFacets,
    this._setFavorite,
    this._getFolders,
    this._saveFolder,
    this._deleteFolder,
    this._import,
  );

  bool _shared = false;
  bool _saved = false;
  List<WorshipSongFolder> _folders = [];
  bool _foldersLoaded = false;
  final Set<int> _favoriting = {};
  String _search = '';
  WorshipSongFilters _filters = WorshipSongFilters.none;
  WorshipSongFacets _facets = const WorshipSongFacets();
  int _facetsRequest = 0;
  bool? _facetsShared;
  List<WorshipSong> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  String? _actionError;
  int _request = 0;
  int _generation = 0;
  final Set<int> _copying = {};
  final Set<int> _inLibrary = {};

  bool get shared => _shared;
  bool get saved => _saved;
  SongLibrary get library => _shared
      ? SongLibrary.shared
      : (_saved ? SongLibrary.saved : SongLibrary.own);
  List<WorshipSongFolder> get folders => _folders;
  WorshipSongFilters get filters => _filters;
  WorshipSongFacets get facets => _facets;
  bool get hasFilters => _filters.isActive;
  List<WorshipSong> get items => _items;
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  String? get actionError => _actionError;
  bool isCopying(int id) => _copying.contains(id);
  bool isInLibrary(int id) => _inLibrary.contains(id);

  Future<void> setLibrary(SongLibrary value) {
    if (value == library && _items.isNotEmpty) return Future.value();
    final wasShared = _shared;
    _saved = value == SongLibrary.saved;
    _shared = value == SongLibrary.shared;
    if (wasShared == _shared) return load();
    _filters = WorshipSongFilters.none;
    _facets = const WorshipSongFacets();
    _facetsShared = null;
    return load();
  }

  Future<void> setShared(bool value) {
    if (value == _shared && !_saved && _items.isNotEmpty) {
      return Future.value();
    }
    _saved = false;
    _shared = value;
    _filters = WorshipSongFilters.none; // the facets differ between libraries
    _facets = const WorshipSongFacets();
    _facetsShared = null;
    return load();
  }

  Future<void> setFilters(WorshipSongFilters value) {
    _filters = value;
    return load();
  }

  Future<void> clearFilters() => setFilters(_filters.cleared());

  /// Shows only the songs of [folder]; null shows the whole library.
  Future<void> setFolder(WorshipSongFolder? folder) =>
      setFilters(_filters.withFolder(folder?.id, folder?.name));

  /// Folders only feed the title menu: a failure leaves the list empty.
  Future<void> loadFolders({bool force = false}) async {
    if (_foldersLoaded && !force) return;
    _foldersLoaded = true;
    try {
      _folders = await _getFolders();
      notifyListeners();
    } catch (_) {
      _foldersLoaded = false;
    }
  }

  /// Creates a folder, or renames it when [id] is given. Returns the error
  /// message, or null when it worked.
  Future<String?> saveFolder(String name, {int? id}) async {
    try {
      final folder = await _saveFolder(name.trim(), id: id);
      if (id != null && _filters.folderId == id) {
        _filters = _filters.withFolder(id, folder.name);
      }
      await loadFolders(force: true);
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo guardar la carpeta.';
    }
  }

  /// Deletes a folder; its songs stay in the library.
  Future<String?> deleteFolder(WorshipSongFolder folder) async {
    try {
      await _deleteFolder(folder.id);
      await loadFolders(force: true);
      if (_filters.folderId == folder.id) await setFolder(null);
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No se pudo eliminar la carpeta.';
    }
  }

  /// Imports songs into the folder being shown, if any, and reloads the list.
  Future<WorshipSongImportResult> importSongs(List<WorshipUpload> files) async {
    final result = await _import(files, folderId: _filters.folderId);
    _facetsShared = null;
    await Future.wait([load(), loadFolders(force: true)]);
    return result;
  }

  bool isFavoriting(int id) => _favoriting.contains(id);

  /// Saves or unsaves [song] at once and rolls back if the API refuses.
  Future<void> toggleFavorite(WorshipSong song) async {
    if (!_favoriting.add(song.id)) return;
    final value = !song.isFavorite;
    final before = _items;
    _replace(song.id, value);
    _actionError = null;
    notifyListeners();
    try {
      await _setFavorite(song.id, value);
    } on Failure catch (f) {
      _items = before;
      _actionError = f.message;
    } catch (_) {
      _items = before;
      _actionError = 'No se pudo guardar la canción.';
    } finally {
      _favoriting.remove(song.id);
      notifyListeners();
    }
  }

  void _replace(int id, bool favorite) {
    _items = [
      for (final s in _items)
        if (s.id != id)
          s
        else if (favorite || !_saved)
          s.withFavorite(favorite),
    ];
  }

  /// Facets only feed the filter sheets: a failure leaves them empty.
  Future<void> _loadFacets() async {
    final request = ++_facetsRequest;
    try {
      final facets = await _getFacets(shared: _shared);
      if (request != _facetsRequest) return;
      _facets = facets;
      _facetsShared = _shared;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setSearch(String value) {
    if (value.trim() == _search) return Future.value();
    _search = value.trim();
    return load();
  }

  Future<void> load({bool keepItems = false, bool silent = false}) async {
    if (silent && _loading) return;
    if (_facetsShared != _shared) _loadFacets();
    final request = ++_request;
    _loading = !silent;
    _loadingMore = false;
    _error = null;
    if (!keepItems) _items = [];
    if (!silent) notifyListeners();
    try {
      if (!_shared) loadFolders();
      final page = await _getSongs(
        shared: _shared,
        saved: _saved,
        search: _search,
        filters: _filters,
      );
      if (request != _request) return;
      _items = page.items;
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } on Failure catch (f) {
      if (request == _request) _error = f.message;
    } catch (_) {
      if (request == _request) _error = 'No se pudieron cargar las canciones.';
    } finally {
      if (request == _request) {
        if (!silent) _loading = false;
        notifyListeners();
      }
    }
  }

  /// Reloads keeping the current rows on screen (pull to refresh).
  Future<void> refresh() => load(keepItems: true);

  /// Refreshes from the API without showing a loading state.
  Future<void> refreshSilently() => load(keepItems: true, silent: true);

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final request = _request;
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await _getSongs(
        shared: _shared,
        saved: _saved,
        search: _search,
        filters: _filters,
        page: _page + 1,
      );
      if (request != _request) return;
      _items = [..._items, ...page.items];
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } catch (_) {
      if (request == _request) _hasMore = false;
    } finally {
      if (request == _request) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  /// A 409 means the church already copied it: that is not an error.
  Future<SongCopyResult> copy(int id) async {
    if (!_copying.add(id)) return SongCopyResult.failed;
    final gen = _generation;
    _actionError = null;
    notifyListeners();
    try {
      await _copy(id);
      if (gen != _generation) return SongCopyResult.failed;
      _inLibrary.add(id);
      return SongCopyResult.copied;
    } on ConflictFailure catch (c) {
      if (gen != _generation) return SongCopyResult.failed;
      if (c.body['existing_song_id'] == null) {
        _actionError = c.message;
        return SongCopyResult.failed;
      }
      _inLibrary.add(id);
      return SongCopyResult.alreadyThere;
    } on Failure catch (f) {
      if (gen == _generation) _actionError = f.message;
      return SongCopyResult.failed;
    } catch (_) {
      if (gen == _generation) _actionError = 'No se pudo copiar la canción.';
      return SongCopyResult.failed;
    } finally {
      if (gen == _generation) {
        _copying.remove(id);
        notifyListeners();
      }
    }
  }

  Future<WorshipSong> loadSong(int id) => _getSong(id);

  /// Creates (or updates when [id] is given) a song and refreshes the list.
  Future<WorshipSong> saveSong(WorshipSongDraft draft, {int? id}) async {
    final song = await _save(draft, id: id);
    _facetsShared = null;
    loadFolders(force: true);
    await load();
    return song;
  }

  void reset() {
    _request++;
    _facetsRequest++;
    _generation++;
    _shared = false;
    _saved = false;
    _folders = [];
    _foldersLoaded = false;
    _favoriting.clear();
    _search = '';
    _filters = WorshipSongFilters.none;
    _facets = const WorshipSongFacets();
    _facetsShared = null;
    _items = [];
    _page = 1;
    _hasMore = false;
    _loading = false;
    _loadingMore = false;
    _error = null;
    _actionError = null;
    _copying.clear();
    _inLibrary.clear();
    notifyListeners();
  }
}
