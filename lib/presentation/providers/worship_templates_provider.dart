import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/entities/worship_template.dart';
import '../../domain/entities/worship_template_plan_result.dart';
import '../../domain/usecases/worship_templates/create_plan_from_template_usecase.dart';
import '../../domain/usecases/worship_templates/delete_worship_template_usecase.dart';
import '../../domain/usecases/worship_templates/list_template_sources_usecase.dart';
import '../../domain/usecases/worship_templates/list_worship_templates_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// The plan templates of the church and the plans created from them.
@lazySingleton
class WorshipTemplatesProvider extends ChangeNotifier with SafeNotifierMixin {
  final ListWorshipTemplatesUseCase _list;
  final DeleteWorshipTemplateUseCase _delete;
  final ListTemplateSourcesUseCase _sources;
  final CreatePlanFromTemplateUseCase _createPlan;

  WorshipTemplatesProvider(
    this._list,
    this._delete,
    this._sources,
    this._createPlan,
  );

  List<WorshipTemplate> templates = [];
  bool loading = false;
  bool busy = false;
  bool loaded = false;
  String? error;
  String? actionError;
  int _generation = 0;

  Future<void> load() async {
    final gen = _generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final fetched = await _list();
      if (gen != _generation) return;
      templates = fetched;
    } catch (e) {
      if (gen != _generation) return;
      error = worshipOrganizeError(e, 'No se pudieron cargar las plantillas.');
    }
    if (gen != _generation) return;
    loaded = error == null;
    loading = false;
    notifyListeners();
  }

  /// Services and events that still have no plan, or null if it failed.
  Future<List<WorshipPlanSource>?> pendingSources() async {
    final gen = _generation;
    actionError = null;
    final today = DateTime.now();
    final from = DateTime(today.year, today.month, today.day);
    try {
      final list = await _sources(from, from.add(const Duration(days: 90)));
      return gen == _generation ? list : null;
    } catch (e) {
      if (gen == _generation) {
        actionError = worshipOrganizeError(e);
        notifyListeners();
      }
      return null;
    }
  }

  Future<WorshipTemplatePlanResult?> createPlan(
    WorshipTemplate template,
    WorshipPlanSource source,
  ) => _run((_) => _createPlan(template.id, source));

  Future<bool> remove(WorshipTemplate template) async {
    final done = await _run((gen) async {
      await _delete(template.id);
      if (gen == _generation) {
        templates = templates.where((t) => t.id != template.id).toList();
      }
      return true;
    });
    return done ?? false;
  }

  Future<T?> _run<T>(Future<T> Function(int gen) action) async {
    final gen = _generation;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      final result = await action(gen);
      return gen == _generation ? result : null;
    } catch (e) {
      if (gen == _generation) actionError = worshipOrganizeError(e);
      return null;
    } finally {
      if (gen == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _generation++;
    templates = [];
    loading = false;
    busy = false;
    loaded = false;
    error = null;
    actionError = null;
    notifyListeners();
  }
}
