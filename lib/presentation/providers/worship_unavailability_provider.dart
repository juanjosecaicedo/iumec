import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_unavailability.dart';
import '../../domain/usecases/create_worship_unavailability_usecase.dart';
import '../../domain/usecases/delete_worship_unavailability_usecase.dart';
import '../../domain/usecases/get_worship_unavailabilities_usecase.dart';
import 'safe_notifier_mixin.dart';

/// The dates on which the member cannot serve.
@lazySingleton
class WorshipUnavailabilityProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final GetWorshipUnavailabilitiesUseCase _get;
  final CreateWorshipUnavailabilityUseCase _create;
  final DeleteWorshipUnavailabilityUseCase _delete;
  WorshipUnavailabilityProvider(this._get, this._create, this._delete);

  List<WorshipUnavailability> _items = [];
  bool _loading = false;
  bool _saving = false;
  String? _error;
  String? _actionError;
  int _generation = 0;

  List<WorshipUnavailability> get items => _items;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  String? get actionError => _actionError;

  bool isUnavailable(DateTime day) => _items.any((u) => u.coversDay(day));

  Future<void> load() async {
    if (_loading) return;
    final gen = _generation;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _get();
      if (gen != _generation) return;
      _items = items;
    } on Failure catch (f) {
      if (gen == _generation) _error = f.message;
    } catch (_) {
      if (gen == _generation) _error = 'No se pudieron cargar tus fechas.';
    } finally {
      if (gen == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// [first] and [last] are days; the whole of both days is covered.
  Future<bool> add(DateTime first, DateTime last, {String? reason}) {
    final note = reason?.trim();
    return _run(
      () => _create(
        startsAt: DateTime(first.year, first.month, first.day),
        endsAt: DateTime(last.year, last.month, last.day, 23, 59, 59),
        reason: note == null || note.isEmpty ? null : note,
      ),
    );
  }

  Future<bool> remove(WorshipUnavailability item) =>
      _run(() => _delete(item.id));

  Future<bool> _run(Future<void> Function() action) async {
    if (_saving) return false;
    final gen = _generation;
    _saving = true;
    _actionError = null;
    notifyListeners();
    try {
      await action();
      final items = await _get();
      if (gen != _generation) return false;
      _items = items;
    } on Failure catch (f) {
      if (gen == _generation) _actionError = f.message;
    } catch (_) {
      if (gen == _generation) _actionError = 'No se pudo completar la acción.';
    }
    if (gen != _generation) return false;
    _saving = false;
    notifyListeners();
    return _actionError == null;
  }

  void reset() {
    _generation++;
    _items = [];
    _loading = false;
    _saving = false;
    _error = null;
    _actionError = null;
    notifyListeners();
  }
}
