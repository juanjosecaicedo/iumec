import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_member_preferences.dart';
import '../../domain/entities/worship_song.dart';
import '../../domain/entities/worship_song_chart.dart';
import '../../domain/entities/worship_song_file.dart';
import '../../domain/entities/worship_song_preferences.dart';
import '../../domain/usecases/change_worship_song_key_usecase.dart';
import '../../domain/usecases/get_worship_song_chart_usecase.dart';
import '../../domain/usecases/get_worship_song_files_usecase.dart';
import '../../domain/usecases/get_worship_song_preferences_usecase.dart';
import '../../domain/usecases/get_worship_song_usecase.dart';
import '../../domain/usecases/reset_worship_song_preferences_usecase.dart';
import '../../domain/usecases/save_worship_member_preferences_usecase.dart';
import '../../domain/usecases/save_worship_song_preferences_usecase.dart';
import 'safe_notifier_mixin.dart';

/// One song's chart with the member's own settings. A new instance per screen.
@injectable
class WorshipChartProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipSongChartUseCase _getChart;
  final GetWorshipSongUseCase _getSong;
  final GetWorshipSongFilesUseCase _getFiles;
  final GetWorshipSongPreferencesUseCase _getPrefs;
  final SaveWorshipSongPreferencesUseCase _saveSongPrefs;
  final SaveWorshipMemberPreferencesUseCase _saveMemberPrefs;
  final ResetWorshipSongPreferencesUseCase _reset;
  final ChangeWorshipSongKeyUseCase _changeKey;

  WorshipChartProvider(
    this._getChart,
    this._getSong,
    this._getFiles,
    this._getPrefs,
    this._saveSongPrefs,
    this._saveMemberPrefs,
    this._reset,
    this._changeKey,
  );

  late int _songId;
  bool _isOwn = true;
  String? _keyOverride;
  WorshipSongChart? _chart;
  WorshipSong? _song;
  List<WorshipSongFile> _files = [];
  bool _loading = false;
  bool _saving = false;
  String? _error;
  String? _actionError;
  int _applyRequest = 0;

  WorshipSongChart? get chart => _chart;
  WorshipSong? get song => _song;
  List<WorshipSongFile> get files => _files;
  bool get loading => _loading;

  int get songId => _songId;

  /// False when the song belongs to another church (shared library).
  bool get isOwn => _isOwn;
  bool get saving => _saving;
  String? get error => _error;
  String? get actionError => _actionError;

  /// [planKey] is the key set for a service; it applies only when the member
  /// has not saved a personal key for this song.
  Future<void> load(int songId, {String? planKey, bool isOwn = true}) async {
    _songId = songId;
    _isOwn = isOwn;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final saved = await _getPrefs(
        songId,
      ).then<WorshipSongPreferences?>((p) => p, onError: (_) => null);
      _keyOverride = saved?.key == null ? planKey : null;
      await _fetchChart();
      _getSong(songId).then((v) {
        _song = v;
        notifyListeners();
      }, onError: (_) {});
      if (isOwn) {
        _getFiles(songId).then((f) {
          _files = f;
          notifyListeners();
        }, onError: (_) {});
      }
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudo cargar la partitura.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchChart() async {
    try {
      _chart = await _getChart(_songId, key: _keyOverride);
    } on ValidationFailure {
      if (_keyOverride == null) rethrow;
      _keyOverride = null; // the service key does not fit this song's mode
      _chart = await _getChart(_songId);
    }
  }

  Future<void> _apply(
    Future<void> Function() save, {
    required String? nextKeyOverride,
  }) async {
    final request = ++_applyRequest;
    final previousKey = _keyOverride;
    _keyOverride = nextKeyOverride;
    _saving = true;
    _actionError = null;
    notifyListeners();
    try {
      await save();
      if (request != _applyRequest) return;
      final fetched = await _fetchChartValue();
      if (request != _applyRequest) return;
      _chart = fetched;
    } on Failure catch (f) {
      if (request == _applyRequest) {
        _keyOverride = previousKey;
        _actionError = f.message;
      }
    } catch (_) {
      if (request == _applyRequest) {
        _keyOverride = previousKey;
        _actionError = 'No se pudo guardar el ajuste.';
      }
    } finally {
      if (request == _applyRequest) {
        _saving = false;
        notifyListeners();
      }
    }
  }

  Future<WorshipSongChart> _fetchChartValue() async {
    try {
      return await _getChart(_songId, key: _keyOverride);
    } on ValidationFailure {
      if (_keyOverride == null) rethrow;
      _keyOverride = null;
      return _getChart(_songId);
    }
  }

  Future<void> _saveSong(
    WorshipSongChart c, {
    String? key,
    int? capo,
    int? speed,
  }) {
    final sounding = key ?? c.soundingKey;
    return _saveSongPrefs(
      _songId,
      WorshipSongPreferences(
        capo: capo ?? c.capo,
        key: sounding == c.defaultKey ? null : sounding,
        autoscrollSpeed: speed ?? c.autoscrollSpeed,
      ),
    );
  }

  Future<void> setKey(String key) {
    final c = _chart;
    if (c == null || key == c.soundingKey) return Future.value();
    return _apply(() => _saveSong(c, key: key), nextKeyOverride: key);
  }

  Future<void> setCapo(int capo) {
    final c = _chart;
    if (c == null || capo < 0 || capo > 11 || capo == c.capo) {
      return Future.value();
    }
    return _apply(
      () => _saveSong(c, capo: capo),
      nextKeyOverride: c.soundingKey,
    );
  }

  Future<void> setAutoscrollSpeed(int speed) {
    final c = _chart;
    if (c == null) return Future.value();
    return _apply(
      () => _saveSong(c, speed: speed.clamp(1, 100)),
      nextKeyOverride: c.soundingKey,
    );
  }

  Future<void> setReading({
    String? view,
    String? notation,
    int? fontSize,
    bool? compact,
    bool? twoColumns,
    String? chordColor,
    String? notesColor,
    bool? showDetails,
  }) {
    final c = _chart;
    if (c == null) return Future.value();
    return _apply(
      () => _saveMemberPrefs(
        WorshipMemberPreferences(
          songView: view ?? c.view,
          chordNotation: notation ?? c.notation,
          fontSize: fontSize ?? c.fontSize,
          lyricsWeight: c.lyricsWeight,
          chordsWeight: c.chordsWeight,
          compactView: compact ?? c.compactView,
          twoColumns: twoColumns ?? c.twoColumns,
          chordColor: chordColor ?? c.chordColor,
          notesColor: notesColor ?? c.notesColor,
          showDetails: showDetails ?? c.showDetails,
        ),
      ),
      nextKeyOverride: c.soundingKey,
    );
  }

  /// After the files screen: show what the editor uploaded or removed.
  Future<void> reloadFiles() async {
    try {
      _files = await _getFiles(_songId);
      notifyListeners();
    } catch (_) {}
  }

  /// Moves the song to [key] for the whole team. The member keeps reading in
  /// their own key, if they saved one.
  Future<void> changeTeamKey(String key) {
    final c = _chart;
    if (c == null || key == c.defaultKey) return Future.value();
    final personal = c.soundingKey == c.defaultKey ? null : c.soundingKey;
    return _apply(() async {
      _song = await _changeKey(_songId, key);
    }, nextKeyOverride: personal);
  }

  Future<void> resetSong() {
    return _apply(() => _reset(_songId), nextKeyOverride: null);
  }
}
