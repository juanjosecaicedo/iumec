import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_play.dart';
import '../../../providers/word_search_game_provider.dart';
import '../../games/game_feel.dart';

/// A word on its way from the grid to its chip.
typedef WsFlight = ({String word, String label, Color color, Offset from, Offset to});

/// The show around a level: each word found flies to its chip and, once the
/// last one lands, the grid celebrates. [finished] tells the screen it may
/// go on to the hidden message or the result.
class WsFx extends ChangeNotifier {
  final layerKey = GlobalKey();
  final gridKey = GlobalKey();
  final _chips = <String, GlobalKey>{};
  final _seen = <String>{};
  final _timers = <Timer>[];

  /// Words whose chip already took its color, and those in the air.
  final landed = <String>{};
  final flights = <WsFlight>[];
  bool celebrating = false;
  bool finished = false;

  /// No movement: the system asks for reduced motion.
  bool calm = false;

  GlobalKey chipKey(String word) => _chips.putIfAbsent(word, () => GlobalKey());

  /// Starts a flight for every word found since the last call.
  void sync(WordSearchGameProvider game) {
    final puzzle = game.puzzle;
    if (puzzle == null) return;
    for (final (i, found) in game.found.toList().indexed) {
      if (_seen.add(found.word)) _launch(found, LuminaFaithDesignSystem.wordTone(i), puzzle);
    }
  }

  void _launch(WordSearchFound found, Color color, WordSearchPuzzle puzzle) {
    final total = puzzle.words.length;
    // The letters jump first.
    _after(380, () {
      final from = _onGrid(found, puzzle.size);
      final to = _center(_chips[found.word]);
      if (calm || from == null || to == null) return _land(found.word, total);
      final label = puzzle.words.firstWhere((w) => w.word == found.word).display.toUpperCase();
      flights.add((word: found.word, label: label, color: color, from: from, to: to));
      notifyListeners();
      _after(600, () => _land(found.word, total));
    });
  }

  void _land(String word, int total) {
    flights.removeWhere((f) => f.word == word);
    landed.add(word);
    GameFeel.play(GameSound.snap);
    notifyListeners();
    if (landed.length == total) _after(250, _celebrate);
  }

  void _celebrate() {
    celebrating = true;
    GameFeel.play(GameSound.wave);
    notifyListeners();
    _after(1200, () {
      finished = true;
      notifyListeners();
    });
  }

  void _after(int ms, VoidCallback action) => _timers.add(Timer(Duration(milliseconds: calm ? 0 : ms), action));

  Offset? _onGrid(WordSearchFound f, int size) {
    final box = gridKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final cell = box.size.width / size / 2;
    return _toLayer(box, Offset((f.start.col + f.end.col + 1) * cell, (f.start.row + f.end.row + 1) * cell));
  }

  Offset? _center(GlobalKey? key) {
    final box = key?.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? _toLayer(box, box.size.center(Offset.zero)) : null;
  }

  Offset? _toLayer(RenderBox box, Offset point) {
    final layer = layerKey.currentContext?.findRenderObject();
    return layer is RenderBox ? layer.globalToLocal(box.localToGlobal(point)) : null;
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}
