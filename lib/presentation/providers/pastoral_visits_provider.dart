import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/pastoral_visit.dart';
import '../../domain/usecases/create_pastoral_visit_usecase.dart';
import '../../domain/usecases/get_pastoral_visits_usecase.dart';

@lazySingleton
class PastoralVisitsProvider extends ChangeNotifier {
  final GetPastoralVisitsUseCase _getVisits;
  final CreatePastoralVisitUseCase _createVisit;

  PastoralVisitsProvider(this._getVisits, this._createVisit);

  List<PastoralVisit> _items = [];
  bool _loading = false;
  bool _submitting = false;
  String? _error;
  String? _actionError;

  List<PastoralVisit> get items => _items;
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get error => _error;
  String? get actionError => _actionError;

  Future<void> load(int memberId) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _getVisits(memberId: memberId);
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar tus visitas.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> createVisit(CreatePastoralVisitParams params) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final created = await _createVisit(params);
      _items = [created, ..._items];
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo solicitar la visita.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
