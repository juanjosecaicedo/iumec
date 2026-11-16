import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/reading_plan.dart';
import '../../domain/usecases/complete_reading_plan_day_usecase.dart';
import '../../domain/usecases/get_reading_plan_detail_usecase.dart';
import '../../domain/usecases/get_reading_plans_usecase.dart';
import '../../domain/usecases/start_reading_plan_usecase.dart';

@lazySingleton
class ReadingPlansProvider extends ChangeNotifier {
  final GetReadingPlansUseCase _getPlans;
  final GetReadingPlanDetailUseCase _getDetail;
  final StartReadingPlanUseCase _startPlan;
  final CompleteReadingPlanDayUseCase _completeDay;

  ReadingPlansProvider(
    this._getPlans,
    this._getDetail,
    this._startPlan,
    this._completeDay,
  );

  List<ReadingPlan> _explore = [];
  bool _exploreLoading = false;
  String? _exploreError;

  List<ReadingPlan> _mine = [];
  bool _mineLoading = false;
  String? _mineError;

  ReadingPlan? _selected;
  bool _detailLoading = false;
  String? _detailError;
  bool _submitting = false;
  String? _actionError;

  List<ReadingPlan> get explore => _explore;
  bool get exploreLoading => _exploreLoading;
  String? get exploreError => _exploreError;

  List<ReadingPlan> get mine => _mine;
  bool get mineLoading => _mineLoading;
  String? get mineError => _mineError;

  ReadingPlan? get selected => _selected;
  bool get detailLoading => _detailLoading;
  String? get detailError => _detailError;
  bool get submitting => _submitting;
  String? get actionError => _actionError;

  Future<void> loadExplore(int memberId) async {
    if (_exploreLoading) return;
    _exploreLoading = true;
    _exploreError = null;
    notifyListeners();
    try {
      final page = await _getPlans(memberId: memberId);
      _explore = page.items;
    } on Failure catch (f) {
      _exploreError = f.message;
    } catch (_) {
      _exploreError = 'Error inesperado al cargar los planes.';
    } finally {
      _exploreLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMine(int memberId) async {
    if (_mineLoading) return;
    _mineLoading = true;
    _mineError = null;
    notifyListeners();
    try {
      final page = await _getPlans(memberId: memberId, mine: true);
      _mine = page.items;
    } on Failure catch (f) {
      _mineError = f.message;
    } catch (_) {
      _mineError = 'Error inesperado al cargar tus planes.';
    } finally {
      _mineLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDetail({
    required int readingPlanId,
    required int memberId,
  }) async {
    _detailLoading = true;
    _detailError = null;
    notifyListeners();
    try {
      _selected = await _getDetail(
        readingPlanId: readingPlanId,
        memberId: memberId,
      );
    } on Failure catch (f) {
      _detailError = f.message;
    } catch (_) {
      _detailError = 'Error inesperado al cargar el plan.';
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }

  Future<bool> startPlan({
    required int readingPlanId,
    required int memberId,
  }) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await _startPlan(readingPlanId: readingPlanId, memberId: memberId);
      await Future.wait([
        loadDetail(readingPlanId: readingPlanId, memberId: memberId),
        loadExplore(memberId),
        loadMine(memberId),
      ]);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo iniciar el plan.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> completeDay({
    required int readingPlanId,
    required int dayId,
    required int memberId,
    String? personalNote,
  }) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await _completeDay(
        readingPlanId: readingPlanId,
        dayId: dayId,
        memberId: memberId,
        personalNote: personalNote,
      );
      await Future.wait([
        loadDetail(readingPlanId: readingPlanId, memberId: memberId),
        loadExplore(memberId),
        loadMine(memberId),
      ]);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo completar el día.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
