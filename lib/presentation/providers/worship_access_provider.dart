import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_ability.dart';
import '../../domain/usecases/get_worship_access_usecase.dart';
import 'safe_notifier_mixin.dart';

/// What the signed-in member may do in the worship ministry. Tabs and buttons
/// of the module read it to decide what to show.
@lazySingleton
class WorshipAccessProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipAccessUseCase _getAccess;
  WorshipAccessProvider(this._getAccess);

  WorshipAccessInfo? _access;
  bool _loading = false;
  String? _error;
  int _generation = 0;

  WorshipAccessInfo? get access => _access;
  bool get loading => _loading;
  String? get error => _error;

  bool can(WorshipAbility ability) => _access?.can(ability) ?? false;
  bool get isOrganizer => _access?.isOrganizer ?? false;

  Future<void> load() async {
    if (_loading) return;
    final gen = _generation;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final access = await _getAccess();
      if (gen != _generation) return;
      _access = access;
    } on Failure catch (f) {
      if (gen == _generation) _error = f.message;
    } catch (_) {
      if (gen == _generation) _error = 'No se pudo cargar tu acceso a alabanza.';
    } finally {
      if (gen == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _generation++;
    _access = null;
    _loading = false;
    _error = null;
    notifyListeners();
  }
}
