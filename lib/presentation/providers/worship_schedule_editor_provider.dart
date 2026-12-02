import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_availability.dart';
import '../../domain/entities/worship_conflict.dart';
import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_plan_summary.dart';
import '../../domain/entities/worship_position.dart';
import '../../domain/usecases/worship_organize/assign_schedule_person_usecase.dart';
import '../../domain/usecases/worship_organize/list_plan_availability_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_groups_usecase.dart';
import '../../domain/usecases/worship_organize/list_worship_positions_usecase.dart';
import '../../domain/usecases/worship_organize/load_schedule_plan_usecase.dart';
import '../../domain/usecases/worship_organize/publish_schedule_plan_usecase.dart';
import '../../domain/usecases/worship_organize/remove_schedule_person_usecase.dart';
import 'safe_notifier_mixin.dart';
import 'worship_organize_error.dart';

/// Result of trying to schedule someone: done, a conflict to confirm, or an error.
class WorshipAssignOutcome {
  final bool ok;
  final List<WorshipConflict> conflicts;
  final String? error;
  const WorshipAssignOutcome({
    this.ok = false,
    this.conflicts = const [],
    this.error,
  });
}

/// Edits the people of one plan. One instance per open editor.
@injectable
class WorshipScheduleEditorProvider extends ChangeNotifier
    with SafeNotifierMixin {
  final LoadSchedulePlanUseCase _load;
  final ListWorshipPositionsUseCase _positions;
  final ListWorshipGroupsUseCase _groups;
  final ListPlanAvailabilityUseCase _availability;
  final AssignSchedulePersonUseCase _assign;
  final RemoveSchedulePersonUseCase _remove;
  final PublishSchedulePlanUseCase _publish;

  WorshipScheduleEditorProvider(
    this._load,
    this._positions,
    this._groups,
    this._availability,
    this._assign,
    this._remove,
    this._publish,
  );

  int? _planId;
  WorshipPlanSummary? plan;
  List<WorshipPosition> positions = [];
  List<WorshipGroup> groups = [];
  List<WorshipAvailability> availability = [];
  bool loading = false;
  bool busy = false;
  String? error;
  String? actionError;

  Future<void> reload() => _planId == null ? Future.value() : load(_planId!);

  Future<void> load(int planId) async {
    _planId = planId;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final loaded = await _load(planId);
      final results = await Future.wait([
        _positions(),
        _groups(),
        // Without it everyone shows as available; the API still answers 409.
        _availability(planId).catchError((_) => <WorshipAvailability>[]),
      ]);
      plan = loaded;
      positions = results[0] as List<WorshipPosition>;
      groups = results[1] as List<WorshipGroup>;
      availability = results[2] as List<WorshipAvailability>;
    } catch (e) {
      error = worshipOrganizeError(e, 'No se pudo cargar la programación.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Whether [memberId] can serve in this plan (null when unknown).
  WorshipAvailability? availabilityFor(int memberId) {
    for (final a in availability) {
      if (a.memberId == memberId) return a;
    }
    return null;
  }

  Future<WorshipAssignOutcome> assign({
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  }) async {
    busy = true;
    notifyListeners();
    try {
      await _assign(
        planId: plan!.id,
        memberId: memberId,
        positionId: positionId,
        teamId: teamId,
        force: force,
      );
      plan = await _load(plan!.id);
      return const WorshipAssignOutcome(ok: true);
    } on WorshipScheduleConflict catch (c) {
      return WorshipAssignOutcome(conflicts: c.conflicts);
    } catch (e) {
      return WorshipAssignOutcome(
        error: worshipOrganizeError(e, 'No se pudo programar a la persona.'),
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> remove(WorshipScheduledPerson person) => _run(() async {
    await _remove(person.id);
    plan = await _load(plan!.id);
  }, 'No se pudo quitar a la persona.');

  Future<bool> publish() => _run(
    () async => plan = await _publish(plan!.id),
    'No se pudo publicar la programación.',
  );

  Future<bool> _run(Future<void> Function() action, String fallback) async {
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      actionError = worshipOrganizeError(e, fallback);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
