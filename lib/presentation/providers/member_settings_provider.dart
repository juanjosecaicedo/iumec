import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_settings.dart';
import '../../domain/usecases/add_family_member_usecase.dart';
import '../../domain/usecases/get_member_full_profile_usecase.dart';
import '../../domain/usecases/remove_family_member_usecase.dart';
import '../../domain/usecases/update_member_preferences_usecase.dart';
import '../../domain/usecases/update_member_profile_usecase.dart';

@lazySingleton
class MemberSettingsProvider extends ChangeNotifier {
  final GetMemberFullProfileUseCase _getProfile;
  final UpdateMemberProfileUseCase _updateProfile;
  final UpdateMemberPreferencesUseCase _updatePreferences;
  final AddFamilyMemberUseCase _addFamily;
  final RemoveFamilyMemberUseCase _removeFamily;

  MemberSettingsProvider(
    this._getProfile,
    this._updateProfile,
    this._updatePreferences,
    this._addFamily,
    this._removeFamily,
  );

  MemberFullProfile? _profile;
  bool _loading = false;
  bool _submitting = false;
  String? _error;
  String? _actionError;

  MemberFullProfile? get profile => _profile;
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get error => _error;
  String? get actionError => _actionError;

  Future<void> load(int memberId) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _getProfile(memberId: memberId);
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar tu perfil.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> saveContact({
    required int memberId,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? birthDate,
    String? gender,
    String? maritalStatus,
    String? emergencyContact,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) async {
    return _run(memberId, () async {
      _profile = await _updateProfile(
        memberId: memberId,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        address: address,
        birthDate: birthDate,
        gender: gender,
        maritalStatus: maritalStatus,
        emergencyContact: emergencyContact,
        emergencyContactPhone: emergencyContactPhone,
        emergencyContactRelationship: emergencyContactRelationship,
      );
    });
  }

  Future<bool> savePreferences({
    required int memberId,
    required MemberPreferences preferences,
  }) async {
    return _run(memberId, () async {
      await _updatePreferences(memberId: memberId, preferences: preferences);
      _profile = await _getProfile(memberId: memberId);
    });
  }

  Future<bool> addFamilyMember({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  }) async {
    return _run(memberId, () async {
      await _addFamily(
        memberId: memberId,
        targetDocumentNumber: targetDocumentNumber,
        relationship: relationship,
      );
      _profile = await _getProfile(memberId: memberId);
    });
  }

  Future<bool> removeFamilyMember({
    required int familyMemberId,
    required int memberId,
  }) async {
    return _run(memberId, () async {
      await _removeFamily(familyMemberId: familyMemberId, memberId: memberId);
      _profile = await _getProfile(memberId: memberId);
    });
  }

  Future<bool> _run(int memberId, Future<void> Function() fn) async {
    if (_submitting) return false;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await fn();
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (_) {
      _actionError = 'No se pudo guardar los cambios.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
