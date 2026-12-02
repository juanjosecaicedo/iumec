import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_organizer.dart';
import '../../domain/usecases/worship_organize/add_worship_organizer_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_organizers_usecase.dart';
import '../../domain/usecases/worship_organize/remove_worship_organizer_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

@lazySingleton
class WorshipOrganizersProvider extends ChangeNotifier with SafeNotifierMixin {
  final ListWorshipOrganizersUseCase _list;
  final AddWorshipOrganizerUseCase _add;
  final RemoveWorshipOrganizerUseCase _remove;

  WorshipOrganizersProvider(this._list, this._add, this._remove);

  List<WorshipOrganizer> organizers = [];
  bool loading = false;
  bool busy = false;
  String? error;
  String? actionError;
  int _generation = 0;

  List<WorshipOrganizer> byRole(WorshipOrganizerRole role) =>
      organizers.where((o) => o.role == role).toList();

  Future<void> load() async {
    final gen = _generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final list = await _list();
      if (gen != _generation) return;
      organizers = list;
    } catch (e) {
      if (gen == _generation) {
        error = worshipOrganizeError(
          e,
          'No se pudieron cargar los organizadores.',
        );
      }
    } finally {
      if (gen == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> add(int memberId, WorshipOrganizerRole role) => _run((gen) async {
    await _add(memberId: memberId, role: role);
    final list = await _list();
    if (gen == _generation) organizers = list;
  }, 'No se pudo agregar al organizador.');

  Future<bool> remove(WorshipOrganizer organizer) => _run((gen) async {
    await _remove(organizer.id);
    if (gen == _generation) {
      organizers = organizers.where((o) => o.id != organizer.id).toList();
    }
  }, 'No se pudo quitar al organizador.');

  Future<bool> _run(
    Future<void> Function(int gen) action,
    String fallback,
  ) async {
    final gen = _generation;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      await action(gen);
      return gen == _generation;
    } catch (e) {
      if (gen == _generation) {
        actionError = worshipOrganizeError(e, fallback);
      }
      return false;
    } finally {
      if (gen == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _generation++;
    organizers = [];
    loading = false;
    busy = false;
    error = null;
    actionError = null;
    notifyListeners();
  }
}
