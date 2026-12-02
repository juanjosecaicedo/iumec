import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_plan_detail.dart';
import '../../domain/usecases/delete_worship_plan_usecase.dart';
import '../../domain/usecases/get_worship_plan_usecase.dart';
import '../../domain/usecases/publish_worship_plan_usecase.dart';
import 'safe_notifier_mixin.dart';

/// The plan shown on the detail screen (one at a time).
@lazySingleton
class WorshipPlanProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipPlanUseCase _getPlan;
  final PublishWorshipPlanUseCase _publish;
  final DeleteWorshipPlanUseCase _delete;
  WorshipPlanProvider(this._getPlan, this._publish, this._delete);

  WorshipPlanDetail? _plan;
  bool _loading = false;
  String? _error;
  bool _acting = false;
  String? _actionError;
  int _request = 0;
  int _generation = 0;

  WorshipPlanDetail? get plan => _plan;
  bool get loading => _loading;
  String? get error => _error;

  /// True while publishing or deleting; [actionError] is the last failure.
  bool get acting => _acting;
  String? get actionError => _actionError;

  /// Opening another plan clears the previous one so it never flashes.
  Future<void> load(int planId, {bool refresh = false}) async {
    final request = ++_request;
    if (_plan?.id != planId) _plan = null;
    _loading = true;
    _error = null;
    if (!refresh || _plan == null) notifyListeners();
    try {
      final loaded = await _getPlan(planId);
      if (request != _request) return;
      _plan = loaded;
    } on Failure catch (f) {
      if (request == _request) _error = f.message;
    } catch (_) {
      if (request == _request) _error = 'No se pudo cargar la programación.';
    } finally {
      if (request == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Takes the plan the setlist editor got back after saving.
  void replace(WorshipPlanDetail plan) {
    _plan = plan;
    notifyListeners();
  }

  /// Publishes the plan and reloads it; false (with [actionError]) on failure.
  Future<bool> publish(int planId) async {
    final gen = _generation;
    final ok = await _act(() => _publish(planId));
    if (ok && gen == _generation) {
      await load(planId, refresh: true);
    }
    return ok;
  }

  /// Deletes the plan; the caller leaves the screen when this is true.
  Future<bool> delete(int planId) async {
    final gen = _generation;
    final ok = await _act(() => _delete(planId));
    if (ok && gen == _generation) _plan = null;
    return ok;
  }

  Future<bool> _act(Future<void> Function() run) async {
    if (_acting) return false;
    final gen = _generation;
    _acting = true;
    _actionError = null;
    notifyListeners();
    try {
      await run();
      return gen == _generation;
    } on Failure catch (f) {
      if (gen == _generation) _actionError = f.message;
    } catch (_) {
      if (gen == _generation) _actionError = 'No se pudo completar la acción.';
    } finally {
      if (gen == _generation) {
        _acting = false;
        notifyListeners();
      }
    }
    return false;
  }

  void reset() {
    _request++;
    _generation++;
    _plan = null;
    _loading = false;
    _error = null;
    _acting = false;
    _actionError = null;
    notifyListeners();
  }
}
