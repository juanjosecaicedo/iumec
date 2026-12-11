import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/grid_line.dart';
import '../../domain/entities/word_search_play.dart';
import '../../domain/usecases/word_search_usecases.dart';
import 'safe_notifier_mixin.dart';

/// One play of a level: the words found, hints, the clock and the result.
/// A new provider per play (factory), so leaving the screen drops the attempt.
@injectable
class WordSearchGameProvider extends ChangeNotifier with SafeNotifierMixin {
  final StartWordSearchLevelUseCase _start;
  final GetWordSearchHintUseCase _hint;
  final CompleteWordSearchLevelUseCase _complete;

  WordSearchGameProvider(this._start, this._hint, this._complete);

  final Stopwatch _clock = Stopwatch();
  final Map<String, WordSearchFound> _found = {};
  final Map<String, WordSearchHint> _hints = {};

  WordSearchAttemptStart? play;
  bool loading = false;
  bool busy = false;
  String? error;
  String? lastFound;
  WordSearchLevelResult? result;

  /// Letters under the finger while dragging, shown above the grid.
  String selectionText = '';
  bool paused = false;

  WordSearchPuzzle? get puzzle => play?.puzzle;
  Duration get elapsed => _clock.elapsed;
  Iterable<WordSearchFound> get found => _found.values;
  bool isFound(String word) => _found.containsKey(word);
  bool get allFound => puzzle != null && _found.length == puzzle!.words.length;
  bool get needsHiddenMessage => allFound && puzzle!.hiddenPattern != null && result == null;
  Iterable<WordSearchHint> get hints => _hints.values.where((h) => !_found.containsKey(h.word));

  Set<GridCell> get foundCells => {
        for (final f in _found.values) ...?gridLine(f.start, f.end),
      };

  /// Letters no word uses, in reading order: the hidden message starts them.
  String get leftoverLetters {
    final p = puzzle!;
    final used = foundCells;
    return [
      for (var r = 0; r < p.size; r++)
        for (var c = 0; c < p.size; c++)
          if (!used.contains(GridCell(r, c))) p.letterAt(GridCell(r, c)),
    ].join();
  }

  Future<void> start(int levelId) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      play = await _start(levelId);
      _clock.start();
    } on Failure catch (f) {
      error = f.message;
    } catch (_) {
      error = 'No pudimos abrir el nivel.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Number of hints already taken for the next word to find (0 to 3).
  int get nextHintStep {
    final p = puzzle;
    if (p == null) return 0;
    final next = p.words.where((w) => !_found.containsKey(w.word)).firstOrNull;
    return next == null ? 0 : (_hints[next.word]?.step ?? 0);
  }

  void showSelection(List<GridCell> cells) {
    final p = puzzle;
    final text = p == null ? '' : cells.map(p.letterAt).join();
    if (text == selectionText) return;
    selectionText = text;
    notifyListeners();
  }

  /// Stops the clock and hides the grid, so a pause does not count or help.
  void togglePause() {
    if (play == null || result != null) return;
    paused = !paused;
    if (paused) {
      _clock.stop();
    } else {
      _clock.start();
    }
    notifyListeners();
  }

  /// Checks the cells between [a] and [b]; returns the word found, if any.
  String? select(GridCell a, GridCell b) {
    final p = puzzle;
    final line = gridLine(a, b);
    if (p == null || line == null || line.length < 3 || result != null) return null;
    final text = line.map(p.letterAt).join();
    final reversed = text.split('').reversed.join();
    for (final w in p.words) {
      if (!_found.containsKey(w.word) && (w.word == text || w.word == reversed)) {
        _found[w.word] = WordSearchFound(word: w.word, start: a, end: b);
        lastFound = w.word;
        if (allFound && p.hiddenPattern == null) complete();
        notifyListeners();
        return w.word;
      }
    }
    return null;
  }

  /// Asks for the next hint of the first word still missing.
  Future<void> requestHint() async {
    final p = puzzle;
    if (p == null || busy || allFound) return;
    final target = p.words.firstWhere((w) => !_found.containsKey(w.word));
    await _guard(() async => _hints[target.word] = await _hint(play!.attemptId, target.word));
  }

  Future<void> complete({String? hiddenAnswer}) async {
    if (play == null || result != null) return;
    _clock.stop();
    await _guard(() async => result = await _complete(
          attemptId: play!.attemptId,
          found: _found.values.toList(),
          hiddenAnswer: hiddenAnswer,
          durationMs: _clock.elapsedMilliseconds,
        ));
  }

  Future<void> _guard(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } on Failure catch (f) {
      error = f.message;
    } catch (_) {
      error = 'Algo salió mal. Intenta de nuevo.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
