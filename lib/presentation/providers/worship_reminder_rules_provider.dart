import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_reminder_rule.dart';
import '../../domain/entities/worship_template.dart';
import '../../domain/usecases/worship_templates/delete_worship_reminder_rule_usecase.dart';
import '../../domain/usecases/worship_templates/list_worship_reminder_rules_usecase.dart';
import '../../domain/usecases/worship_templates/list_worship_templates_usecase.dart';
import '../../domain/usecases/worship_templates/save_worship_reminder_rule_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// The reminder rules of the church (managers only).
@lazySingleton
class WorshipReminderRulesProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final ListWorshipReminderRulesUseCase _list;
  final SaveWorshipReminderRuleUseCase _save;
  final DeleteWorshipReminderRuleUseCase _delete;
  final ListWorshipTemplatesUseCase _templatesList;

  WorshipReminderRulesProvider(
    this._list,
    this._save,
    this._delete,
    this._templatesList,
  );

  List<WorshipReminderRule> rules = [];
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
      rules = fetched;
    } catch (e) {
      if (gen != _generation) return;
      error = worshipOrganizeError(e, 'No se pudieron cargar las reglas.');
    }
    if (gen != _generation) return;
    loaded = error == null;
    loading = false;
    notifyListeners();
    // The template names are decoration: a failure here is not an error.
    try {
      final fetchedTemplates = await _templatesList();
      if (gen != _generation) return;
      templates = fetchedTemplates;
      notifyListeners();
    } catch (_) {}
  }

  String? templateName(int? id) =>
      templates.where((t) => t.id == id).firstOrNull?.name;

  Future<bool> save(WorshipReminderRule rule) => _run((gen) async {
    final saved = await _save(rule);
    if (gen != _generation) return;
    rules = rule.id == 0
        ? [...rules, saved]
        : [for (final r in rules) r.id == saved.id ? saved : r];
  });

  Future<bool> remove(WorshipReminderRule rule) => _run((gen) async {
    await _delete(rule.id);
    if (gen != _generation) return;
    rules = rules.where((r) => r.id != rule.id).toList();
  });

  Future<bool> _run(Future<void> Function(int gen) action) async {
    final gen = _generation;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      await action(gen);
      return gen == _generation;
    } catch (e) {
      if (gen == _generation) actionError = worshipOrganizeError(e);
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
    rules = [];
    templates = [];
    loading = false;
    busy = false;
    loaded = false;
    error = null;
    actionError = null;
    notifyListeners();
  }
}
