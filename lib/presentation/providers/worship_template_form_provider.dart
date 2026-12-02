import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_position.dart';
import '../../domain/entities/worship_template.dart';
import '../../domain/usecases/worship_templates/list_template_groups_usecase.dart';
import '../../domain/usecases/worship_templates/list_template_positions_usecase.dart';
import '../../domain/usecases/worship_templates/save_worship_template_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// State of the form that creates or edits one template. One per screen.
@injectable
class WorshipTemplateFormProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final SaveWorshipTemplateUseCase _save;
  final ListTemplatePositionsUseCase _positions;
  final ListTemplateGroupsUseCase _groups;

  WorshipTemplateFormProvider(this._save, this._positions, this._groups);

  int id = 0;
  List<WorshipTemplateMoment> moments = [];
  List<WorshipTemplateSlot> slots = [];
  List<WorshipPosition> positions = [];
  List<WorshipGroup> groups = [];
  bool saving = false;
  String? nameError;
  String? error;

  void start(WorshipTemplate? template) {
    id = template?.id ?? 0;
    moments = [...?template?.moments];
    slots = [...?template?.slots];
  }

  Future<void> loadOptions() async {
    try {
      positions = await _positions();
      groups = await _groups();
    } catch (e) {
      error = worshipOrganizeError(e, 'No se pudieron cargar las posiciones.');
    }
    notifyListeners();
  }

  void saveMoment(int? index, WorshipTemplateMoment moment) {
    index == null ? moments.add(moment) : moments[index] = moment;
    notifyListeners();
  }

  void removeMoment(int index) {
    moments.removeAt(index);
    notifyListeners();
  }

  /// [to] is already adjusted for the removal (`onReorderItem`).
  void reorderMoment(int from, int to) {
    moments.insert(to, moments.removeAt(from));
    notifyListeners();
  }

  void addSlot(WorshipTemplateSlot slot) {
    slots = [...slots, slot];
    notifyListeners();
  }

  void removeSlot(int index) {
    slots = [...slots]..removeAt(index);
    notifyListeners();
  }

  Future<WorshipTemplate?> save({
    required String name,
    String? planTitle,
    String? notes,
  }) async {
    if (name.trim().isEmpty) {
      nameError = 'Escribe el nombre de la plantilla.';
      notifyListeners();
      return null;
    }
    saving = true;
    nameError = error = null;
    notifyListeners();
    try {
      return await _save(
        WorshipTemplate(
          id: id,
          name: name.trim(),
          planTitle: _blank(planTitle),
          notes: _blank(notes),
          moments: moments,
          slots: slots,
        ),
      );
    } catch (e) {
      final first = e is ValidationFailure
          ? e.fieldErrors['name']?.firstOrNull
          : null;
      nameError = first;
      error = first == null ? worshipOrganizeError(e) : null;
      return null;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  String? _blank(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
}
