import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/entities/worship_plan_summary.dart';
import '../../domain/usecases/worship_organize/create_schedule_plan_usecase.dart';
import '../../domain/usecases/worship_organize/list_plan_sources_usecase.dart';
import '../../domain/usecases/worship_organize/list_schedule_plans_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// The plans the scheduler can edit and what is still left to plan.
@lazySingleton
class WorshipSchedulingProvider extends ChangeNotifier with SafeNotifierMixin {
  final ListSchedulePlansUseCase _plans;
  final ListPlanSourcesUseCase _sources;
  final CreateSchedulePlanUseCase _create;

  WorshipSchedulingProvider(this._plans, this._sources, this._create);

  List<WorshipPlanSummary> plans = [];
  List<WorshipPlanSource> sources = [];
  bool loading = false;
  bool creating = false;
  String? error;
  String? actionError;
  int _generation = 0;

  Future<void> load() async {
    final gen = _generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final today = DateTime.now();
      final from = DateTime(today.year, today.month, today.day);
      final results = await Future.wait([
        _plans(from, from.add(const Duration(days: 120))),
        _sources(from, from.add(const Duration(days: 60))),
      ]);
      if (gen != _generation) return;
      plans = results[0] as List<WorshipPlanSummary>;
      sources = results[1] as List<WorshipPlanSource>;
    } catch (e) {
      if (gen == _generation) {
        error = worshipOrganizeError(
          e,
          'No se pudieron cargar las programaciones.',
        );
      }
    } finally {
      if (gen == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// Creates a draft for [source]; null when it failed ([actionError] says why).
  Future<WorshipPlanSummary?> create(WorshipPlanSource source) async {
    final gen = _generation;
    creating = true;
    actionError = null;
    notifyListeners();
    try {
      final plan = await _create(source);
      if (gen != _generation) return null;
      sources = sources.where((s) => s != source).toList();
      plans = [...plans, plan]
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
      return plan;
    } catch (e) {
      if (gen == _generation) {
        actionError = worshipOrganizeError(
          e,
          'No se pudo crear la programación.',
        );
      }
      return null;
    } finally {
      if (gen == _generation) {
        creating = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _generation++;
    plans = [];
    sources = [];
    loading = false;
    creating = false;
    error = null;
    actionError = null;
    notifyListeners();
  }
}
