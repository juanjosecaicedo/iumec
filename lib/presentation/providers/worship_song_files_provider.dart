import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_song_file.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/usecases/add_worship_song_file_usecase.dart';
import '../../domain/usecases/delete_worship_song_file_usecase.dart';
import '../../domain/usecases/get_worship_song_files_usecase.dart';
import '../../domain/usecases/rename_worship_song_file_usecase.dart';

/// The files of one song for its editors: upload, add links, rename, delete.
@injectable
class WorshipSongFilesProvider extends ChangeNotifier {
  final GetWorshipSongFilesUseCase _get;
  final AddWorshipSongFileUseCase _add;
  final RenameWorshipSongFileUseCase _rename;
  final DeleteWorshipSongFileUseCase _delete;

  WorshipSongFilesProvider(this._get, this._add, this._rename, this._delete);

  late int _songId;
  List<WorshipSongFile> _files = [];
  bool _loading = false;
  bool _busy = false;
  String? _error;

  List<WorshipSongFile> get files => _files;
  bool get loading => _loading;
  bool get busy => _busy;
  String? get error => _error;

  List<WorshipSongFile> ofKind(String kind) =>
      _files.where((f) => f.kind == kind).toList();

  Future<void> load(int songId) async {
    _songId = songId;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _files = await _get(songId);
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudieron cargar los archivos.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> upload(List<WorshipUpload> uploads) => _run(() async {
    for (final u in uploads) {
      _files = [..._files, await _add(_songId, file: u)];
      notifyListeners();
    }
  });

  Future<bool> addLink(String name, String url) => _run(() async {
    _files = [..._files, await _add(_songId, name: name, url: url)];
  });

  Future<bool> rename(WorshipSongFile file, String name, {String? url}) =>
      _run(() async {
        final updated = await _rename(file.id, name, url: url);
        _files = [for (final f in _files) f.id == file.id ? updated : f];
      });

  Future<bool> delete(WorshipSongFile file) => _run(() async {
    await _delete(file.id);
    _files = _files.where((f) => f.id != file.id).toList();
  });

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on Failure catch (f) {
      _error = f is ValidationFailure && f.fieldErrors.isNotEmpty
          ? f.fieldErrors.values.expand((e) => e).join(' ')
          : f.message;
      return false;
    } catch (_) {
      _error = 'No se pudo completar la acción.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
