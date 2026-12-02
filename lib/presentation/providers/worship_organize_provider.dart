import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/usecases/worship_organize/list_plan_sources_usecase.dart';
import '../../domain/usecases/worship_organize/list_schedule_plans_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_groups_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_positions_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// Numbers behind the organizer panel: what is left to schedule and the
/// subtitles of each row.
@lazySingleton
class WorshipOrganizeProvider extends ChangeNotifier with SafeNotifierMixin {
  final ListPlanSourcesUseCase _sources;
  final ListSchedulePlansUseCase _plans;
  final ListWorshipGroupsUseCase _groups;
  final ListWorshipPositionsUseCase _positions;

  WorshipOrganizeProvider(
    this._sources,
    this._plans,
    this._groups,
    this._positions,
  );

  List<WorshipPlanSource> pending = [];
  int published = 0;
  int drafts = 0;
  List<String> groupNames = [];
  int positionsCount = 0;
  int leadingPositions = 0;
  bool loading = false;
  String? error;
  int _request = 0;

  WorshipPlanSource? get nearest => pending.isEmpty ? null : pending.first;

  Future<void> load({
    required bool canSchedule,
    required bool canSettings,
    bool silent = false,
  }) async {
    if (silent && loading) return;
    final request = ++_request;
    loading = !silent;
    error = null;
    if (!canSchedule) {
      pending = [];
      drafts = 0;
      published = 0;
    }
    if (!canSettings) {
      groupNames = [];
      positionsCount = 0;
      leadingPositions = 0;
    }
    if (!silent) notifyListeners();
    try {
      final today = DateTime.now();
      if (canSchedule) {
        final list = await _sources(today, today.add(const Duration(days: 28)));
        if (request != _request) return;
        pending = [...list]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        final plans = await _plans(today, today.add(const Duration(days: 120)));
        if (request != _request) return;
        drafts = plans.where((p) => p.isDraft).length;
        published = plans.length - drafts;
      }
      if (canSettings) {
        final groups = await _groups();
        if (request != _request) return;
        groupNames = groups.map((g) => g.name).toList();
        final positions = await _positions();
        if (request != _request) return;
        positionsCount = positions.length;
        leadingPositions = positions.where((p) => p.leadsWorship).length;
      }
    } catch (e) {
      if (request == _request) {
        error = worshipOrganizeError(e, 'No se pudo cargar el panel.');
      }
    } finally {
      if (request == _request) {
        if (!silent) loading = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _request++;
    pending = [];
    published = 0;
    drafts = 0;
    groupNames = [];
    positionsCount = 0;
    leadingPositions = 0;
    loading = false;
    error = null;
    notifyListeners();
  }
}
