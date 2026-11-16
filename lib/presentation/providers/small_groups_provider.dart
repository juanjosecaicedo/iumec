import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/small_group.dart';
import '../../domain/usecases/approve_small_group_member_usecase.dart';
import '../../domain/usecases/get_small_group_detail_usecase.dart';
import '../../domain/usecases/get_small_groups_usecase.dart';
import '../../domain/usecases/join_small_group_usecase.dart';
import '../../domain/usecases/leave_small_group_usecase.dart';
import '../../domain/usecases/record_small_group_session_usecase.dart';

@lazySingleton
class SmallGroupsProvider extends ChangeNotifier {
  final GetSmallGroupsUseCase _getGroups;
  final GetSmallGroupDetailUseCase _getDetail;
  final JoinSmallGroupUseCase _join;
  final LeaveSmallGroupUseCase _leave;
  final ApproveSmallGroupMemberUseCase _approve;
  final RecordSmallGroupSessionUseCase _recordSession;

  SmallGroupsProvider(
    this._getGroups,
    this._getDetail,
    this._join,
    this._leave,
    this._approve,
    this._recordSession,
  );

  List<SmallGroup> _exploreItems = [];
  bool _exploreLoading = false;
  String? _exploreError;

  List<SmallGroup> _myItems = [];
  bool _myLoading = false;
  String? _myError;

  SmallGroup? _selected;
  bool _detailLoading = false;
  String? _detailError;
  bool _submitting = false;
  String? _actionError;

  List<SmallGroup> get exploreItems => _exploreItems;
  bool get exploreLoading => _exploreLoading;
  String? get exploreError => _exploreError;

  List<SmallGroup> get myItems => _myItems;
  bool get myLoading => _myLoading;
  String? get myError => _myError;

  SmallGroup? get selected => _selected;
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
      final page = await _getGroups(memberId: memberId);
      _exploreItems = page.items;
    } on Failure catch (f) {
      _exploreError = f.message;
    } catch (_) {
      _exploreError = 'Error inesperado al cargar las células.';
    } finally {
      _exploreLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMine(int memberId) async {
    if (_myLoading) return;
    _myLoading = true;
    _myError = null;
    notifyListeners();
    try {
      final page = await _getGroups(memberId: memberId, mine: true);
      _myItems = page.items;
    } on Failure catch (f) {
      _myError = f.message;
    } catch (_) {
      _myError = 'Error inesperado al cargar tus células.';
    } finally {
      _myLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDetail({
    required int smallGroupId,
    required int memberId,
  }) async {
    _detailLoading = true;
    _detailError = null;
    notifyListeners();
    try {
      _selected = await _getDetail(
        smallGroupId: smallGroupId,
        memberId: memberId,
      );
    } on Failure catch (f) {
      _detailError = f.message;
    } catch (_) {
      _detailError = 'Error inesperado al cargar la célula.';
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }

  Future<bool> join({required int smallGroupId, required int memberId}) async {
    return _runAction(
      () => _join(smallGroupId: smallGroupId, memberId: memberId),
      smallGroupId: smallGroupId,
      memberId: memberId,
    );
  }

  Future<bool> leave({required int smallGroupId, required int memberId}) async {
    return _runAction(
      () => _leave(smallGroupId: smallGroupId, memberId: memberId),
      smallGroupId: smallGroupId,
      memberId: memberId,
    );
  }

  Future<bool> approveMember({
    required int smallGroupId,
    required int targetMemberId,
    required int memberId,
  }) async {
    return _runAction(
      () => _approve(
        smallGroupId: smallGroupId,
        targetMemberId: targetMemberId,
        memberId: memberId,
      ),
      smallGroupId: smallGroupId,
      memberId: memberId,
    );
  }

  Future<bool> recordSession(RecordSmallGroupSessionParams params) async {
    return _runAction(
      () => _recordSession(params),
      smallGroupId: params.smallGroupId,
      memberId: params.memberId,
    );
  }

  Future<bool> _runAction(
    Future<void> Function() action, {
    required int smallGroupId,
    required int memberId,
  }) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await action();
      await Future.wait([
        loadDetail(smallGroupId: smallGroupId, memberId: memberId),
        loadExplore(memberId),
        loadMine(memberId),
      ]);
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo completar la acción.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
