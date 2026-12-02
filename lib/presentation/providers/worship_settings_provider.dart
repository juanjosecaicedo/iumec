import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_position.dart';
import '../../domain/usecases/worship_organize/add_worship_group_usecase.dart';
import '../../domain/usecases/worship_organize/delete_worship_position_usecase.dart';
import '../../domain/usecases/worship_organize/list_available_teams_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_groups_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_positions_usecase.dart';
import '../../domain/usecases/worship_organize/remove_worship_group_usecase.dart';
import '../../domain/usecases/worship_organize/save_worship_position_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// Worship groups and positions of the church.
@lazySingleton
class WorshipSettingsProvider extends ChangeNotifier with SafeNotifierMixin {
  final ListWorshipGroupsUseCase _groups;
  final ListAvailableTeamsUseCase _available;
  final AddWorshipGroupUseCase _addGroup;
  final RemoveWorshipGroupUseCase _removeGroup;
  final ListWorshipPositionsUseCase _positions;
  final SaveWorshipPositionUseCase _savePosition;
  final DeleteWorshipPositionUseCase _deletePosition;

  WorshipSettingsProvider(
    this._groups,
    this._available,
    this._addGroup,
    this._removeGroup,
    this._positions,
    this._savePosition,
    this._deletePosition,
  );

  List<WorshipGroup> groups = [];
  List<WorshipAvailableTeam> availableTeams = [];
  List<WorshipPosition> positions = [];
  bool loading = false;
  bool busy = false;
  String? error;
  String? actionError;
  int _generation = 0;

  Future<void> loadGroups() => _load((gen) async {
    final fetched = await _groups();
    if (gen == _generation) groups = fetched;
  });

  /// Sections already used by the positions, to suggest them in the form.
  List<String> get sections => {
    for (final p in positions)
      if (p.groupName != null) p.groupName!,
  }.toList();

  Future<void> loadPositions() => _load((gen) async {
    final fetched = await _positions();
    if (gen == _generation) positions = fetched;
  });

  Future<void> loadAvailableTeams() async {
    final gen = _generation;
    actionError = null;
    try {
      final fetched = await _available();
      if (gen != _generation) return;
      availableTeams = fetched;
    } catch (e) {
      if (gen != _generation) return;
      actionError = worshipOrganizeError(
        e,
        'No se pudieron cargar los equipos.',
      );
    }
    notifyListeners();
  }

  Future<bool> addGroup(int teamId) => _run((gen) async {
    final added = await _addGroup(teamId);
    if (gen != _generation) return;
    groups = [...groups, added];
    availableTeams = availableTeams.where((t) => t.id != teamId).toList();
  }, 'No se pudo agregar el grupo.');

  Future<bool> removeGroup(WorshipGroup group) => _run((gen) async {
    await _removeGroup(group.id);
    if (gen != _generation) return;
    groups = groups.where((g) => g.id != group.id).toList();
  }, 'No se pudo quitar el grupo.');

  Future<bool> savePosition({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  }) => _run((gen) async {
    await _savePosition(
      id: id,
      name: name,
      leadsWorship: leadsWorship,
      groupName: groupName,
    );
    final fetched = await _positions();
    if (gen == _generation) positions = fetched;
  }, 'No se pudo guardar la posición.');

  Future<bool> deletePosition(WorshipPosition position) => _run((gen) async {
    await _deletePosition(position.id);
    if (gen != _generation) return;
    positions = positions.where((p) => p.id != position.id).toList();
  }, 'No se pudo eliminar la posición.');

  Future<void> _load(Future<void> Function(int gen) action) async {
    final gen = _generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action(gen);
    } catch (e) {
      if (gen == _generation) {
        error = worshipOrganizeError(e, 'No se pudo cargar la información.');
      }
    } finally {
      if (gen == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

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
    groups = [];
    availableTeams = [];
    positions = [];
    loading = false;
    busy = false;
    error = null;
    actionError = null;
    notifyListeners();
  }
}
