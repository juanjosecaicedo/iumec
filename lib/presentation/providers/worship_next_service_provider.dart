import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_assignment.dart';
import '../../domain/usecases/get_next_worship_service_usecase.dart';
import 'safe_notifier_mixin.dart';

/// "Tu próximo servicio" of the home. Failures are silent: no card, no error.
@lazySingleton
class WorshipNextServiceProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetNextWorshipServiceUseCase _getNext;
  WorshipNextServiceProvider(this._getNext);

  WorshipAssignment? _next;
  bool _loaded = false;
  Future<void>? _pending;
  int _generation = 0;

  WorshipAssignment? get next => _next;

  /// Loads once; later calls reuse the data unless [force] is true.
  Future<void> load({bool force = false}) {
    if (_loaded && !force) return Future.value();
    final gen = _generation;
    return _pending ??= _fetch(gen).whenComplete(() {
      if (gen == _generation) _pending = null;
    });
  }

  Future<void> _fetch(int gen) async {
    WorshipAssignment? result;
    try {
      result = await _getNext();
    } catch (_) {
      result = null;
    }
    if (gen != _generation) return;
    _next = result;
    _loaded = true;
    notifyListeners();
  }

  void reset() {
    _generation++;
    _pending = null;
    _next = null;
    _loaded = false;
    notifyListeners();
  }

  void clear() => reset();
}
