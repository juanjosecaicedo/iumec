import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_assignment.dart';
import '../../domain/usecases/get_worship_assignments_usecase.dart';
import '../../domain/usecases/respond_worship_assignment_usecase.dart';
import 'safe_notifier_mixin.dart';

enum WorshipAgendaFilter { upcoming, pending, past }

/// "Mi agenda": the member's invitations and services, and the answers to them.
@lazySingleton
class WorshipAgendaProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWorshipAssignmentsUseCase _getAssignments;
  final RespondWorshipAssignmentUseCase _respond;
  WorshipAgendaProvider(this._getAssignments, this._respond);

  WorshipAgendaFilter _filter = WorshipAgendaFilter.upcoming;
  List<WorshipAssignment> _upcoming = [];
  List<WorshipAssignment>? _past;
  bool _loading = false;
  bool _responding = false;
  String? _error;
  String? _actionError;
  int _request = 0;
  int _generation = 0;

  WorshipAgendaFilter get filter => _filter;
  bool get loading => _loading;
  bool get responding => _responding;
  String? get error => _error;
  String? get actionError => _actionError;

  List<WorshipAssignment> get pending =>
      _upcoming.where((a) => a.isPending).toList();

  /// The next invitation waiting for an answer, shown as the highlighted card.
  WorshipAssignment? get featured => pending.isEmpty ? null : pending.first;

  List<DateTime> get serviceDates =>
      _upcoming.map((a) => a.planStartsAt).toList();

  List<WorshipAssignment> get visible => switch (_filter) {
    WorshipAgendaFilter.upcoming =>
      _upcoming.where((a) => a != featured).toList(),
    WorshipAgendaFilter.pending => pending,
    WorshipAgendaFilter.past => _past ?? const [],
  };

  Future<void> setFilter(WorshipAgendaFilter value) async {
    _filter = value;
    notifyListeners();
    if (value == WorshipAgendaFilter.past && _past == null) await load();
  }

  Future<void> load({bool silent = false}) async {
    if (silent && _loading) return;
    final request = ++_request;
    final filter = _filter;
    _loading = !silent;
    _error = null;
    if (!silent) notifyListeners();
    try {
      final upcoming = await _getAssignments();
      if (request != _request) return;
      _upcoming = upcoming;
      if (filter == WorshipAgendaFilter.past) {
        final all = await _getAssignments(past: true);
        if (request != _request) return;
        final now = DateTime.now();
        _past = all.where((a) => a.planStartsAt.isBefore(now)).toList()
          ..sort((a, b) => b.planStartsAt.compareTo(a.planStartsAt));
      } else {
        _past = null;
      }
    } on Failure catch (f) {
      if (request == _request) _error = f.message;
    } catch (_) {
      if (request == _request) _error = 'No se pudo cargar tu agenda.';
    } finally {
      if (request == _request) {
        if (!silent) _loading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> respond(
    WorshipAssignment assignment,
    WorshipAssignmentStatus status, {
    String? reason,
  }) async {
    if (_responding) return false;
    final gen = _generation;
    _responding = true;
    _actionError = null;
    notifyListeners();
    try {
      await _respond(assignment.id, status, declineReason: reason);
    } on Failure catch (f) {
      if (gen == _generation) _actionError = f.message;
    } catch (_) {
      if (gen == _generation) _actionError = 'No se pudo enviar tu respuesta.';
    }
    if (gen != _generation) return false;
    final ok = _actionError == null;
    _responding = false;
    notifyListeners();
    if (ok) await load();
    return ok;
  }

  void reset() {
    _request++;
    _generation++;
    _filter = WorshipAgendaFilter.upcoming;
    _upcoming = [];
    _past = null;
    _loading = false;
    _responding = false;
    _error = null;
    _actionError = null;
    notifyListeners();
  }
}
