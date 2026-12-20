import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/kids/kid_checkin.dart';
import '../../domain/entities/kids/kid_child.dart';
import '../../domain/entities/kids/kid_service.dart';
import '../../domain/entities/kids/new_kid.dart';
import '../../domain/usecases/add_kid_usecase.dart';
import '../../domain/usecases/get_active_kids_checkins_usecase.dart';
import '../../domain/usecases/get_kids_family_usecase.dart';
import '../../domain/usecases/get_kids_services_usecase.dart';
import '../../domain/usecases/pre_checkin_kids_usecase.dart';
import '../../domain/usecases/respond_kid_alert_usecase.dart';
import '../../domain/usecases/update_kid_care_usecase.dart';

/// "My children": the family, today's services, the check-in pass and the teachers' calls.
@lazySingleton
class KidsCheckinProvider extends ChangeNotifier {
  final GetKidsFamilyUseCase _getFamily;
  final GetKidsServicesUseCase _getServices;
  final GetActiveKidsCheckinsUseCase _getActive;
  final PreCheckinKidsUseCase _preCheckin;
  final RespondKidAlertUseCase _respond;
  final AddKidUseCase _addKid;
  final UpdateKidCareUseCase _updateCare;

  KidsCheckinProvider(this._getFamily, this._getServices, this._getActive, this._preCheckin, this._respond,
      this._addKid, this._updateCare);

  KidsFamily? family;
  KidsServices services = const KidsServices();
  List<KidCheckinPass> passes = const [];
  bool loading = false;
  String? error;

  KidCheckinPass? get activePass => passes.where((p) => p.isActive).firstOrNull;

  Future<void> load(int memberId) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([_getFamily(memberId), _getServices(memberId), _getActive(memberId)]);
      family = results[0] as KidsFamily;
      services = results[1] as KidsServices;
      passes = results[2] as List<KidCheckinPass>;
    } on Failure catch (failure) {
      error = failure.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPasses(int memberId) async {
    try {
      passes = await _getActive(memberId);
      notifyListeners();
    } catch (_) {
      // Keeps the last pass on screen when the network drops.
    }
  }

  Future<KidCheckinPass> preCheckin(int memberId, int serviceId, List<int> childIds) async {
    final pass = await _preCheckin(memberId, serviceId, childIds);
    passes = [pass, ...passes.where((p) => p.id != pass.id)];
    notifyListeners();
    return pass;
  }

  Future<void> respond(int memberId, KidAlert alert, {required bool onMyWay}) async {
    await _respond(memberId, alert.id, onMyWay: onMyWay);
    await refreshPasses(memberId);
  }

  Future<void> addKid(int memberId, NewKid kid) async {
    family = await _addKid(memberId, kid);
    notifyListeners();
  }

  Future<void> updateCare(int memberId, int childId, {String? allergies, String? medicalNotes}) async {
    family = await _updateCare(memberId, childId, allergies: allergies, medicalNotes: medicalNotes);
    notifyListeners();
  }
}
