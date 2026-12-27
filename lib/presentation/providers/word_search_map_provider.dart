import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/word_search_map.dart';
import '../../domain/usecases/word_search_usecases.dart';
import 'loadable.dart';
import 'safe_notifier_mixin.dart';

/// The word search map: totals, the level to continue with, the worlds and
/// the levels of the world on screen.
@lazySingleton
class WordSearchMapProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWordSearchMapUseCase _getMap;
  final GetWordSearchWorldUseCase _getWorld;

  WordSearchMapProvider(this._getMap, this._getWorld);

  final Loadable<WordSearchMap> map = Loadable();
  final Map<int, Loadable<WordSearchWorldLevels>> _worlds = {};
  int? _selectedWorldId;

  int? get selectedWorldId => _selectedWorldId ?? map.value?.currentWorldId;

  Loadable<WordSearchWorldLevels>? get selectedWorld =>
      selectedWorldId == null ? null : _worlds[selectedWorldId];

  /// The automatic levels follow the last world once the member is past every world.
  bool get showsEndless {
    final value = map.value;
    if (value?.endless == null || value!.worlds.isEmpty) return value?.endless != null;
    return selectedWorldId == value.worlds.last.id;
  }

  Future<void> load({bool silent = false}) async {
    await map.run(_getMap, fallbackError: 'No pudimos cargar la sopa de letras.', notify: notifyListeners, silent: silent);
    final id = selectedWorldId;
    if (id != null) await loadWorld(id, silent: silent);
  }

  Future<void> loadWorld(int worldId, {bool silent = false}) {
    final slot = _worlds.putIfAbsent(worldId, Loadable.new);
    return slot.run(() => _getWorld(worldId), fallbackError: 'No pudimos cargar el mundo.', notify: notifyListeners, silent: silent);
  }

  /// Shows another world; [delta] -1 is the previous one, 1 the next.
  void moveWorld(int delta) {
    final worlds = map.value?.worlds ?? const [];
    final index = worlds.indexWhere((w) => w.id == selectedWorldId);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= worlds.length) return;
    _selectedWorldId = worlds[target].id;
    notifyListeners();
    loadWorld(_selectedWorldId!);
  }

  /// After a level: totals and the world on screen are refreshed, and the map
  /// follows the member to the world of their next level. When they have just
  /// finished the world on screen it stays, so they see the way out open.
  Future<void> refresh() async {
    final here = selectedWorldId;
    final before = map.value?.next;
    await map.run(
      _getMap,
      fallbackError: 'No pudimos cargar la sopa de letras.',
      notify: () {
        final next = map.value?.next;
        final finished = here != null && before?.worldId == here && next != null && next.id != before?.id && next.worldId != here;
        _selectedWorldId = finished ? here : null;
        notifyListeners();
      },
      silent: true,
    );
    final id = selectedWorldId;
    if (id != null) await loadWorld(id, silent: true);
  }
}
