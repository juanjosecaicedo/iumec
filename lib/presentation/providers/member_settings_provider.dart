import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_avatar.dart';
import '../../domain/entities/member_contact_field.dart';
import '../../domain/entities/member_profile_changes.dart';
import '../../domain/entities/member_settings.dart';
import '../../domain/usecases/add_family_member_usecase.dart';
import '../../domain/usecases/confirm_member_contact_change_usecase.dart';
import '../../domain/usecases/get_member_full_profile_usecase.dart';
import '../../domain/usecases/remove_family_member_usecase.dart';
import '../../domain/usecases/request_member_contact_change_usecase.dart';
import '../../domain/usecases/update_member_preferences_usecase.dart';
import '../../domain/usecases/update_member_profile_usecase.dart';

@lazySingleton
class MemberSettingsProvider extends ChangeNotifier {
  final GetMemberFullProfileUseCase _getProfile;
  final UpdateMemberProfileUseCase _updateProfile;
  final UpdateMemberPreferencesUseCase _updatePreferences;
  final AddFamilyMemberUseCase _addFamily;
  final RemoveFamilyMemberUseCase _removeFamily;
  final RequestMemberContactChangeUseCase _requestContactChange;
  final ConfirmMemberContactChangeUseCase _confirmContactChange;

  MemberSettingsProvider(
    this._getProfile,
    this._updateProfile,
    this._updatePreferences,
    this._addFamily,
    this._removeFamily,
    this._requestContactChange,
    this._confirmContactChange,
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

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  /// Shows a picture the member just picked, without reloading the profile.
  void applyAvatar(MemberAvatar avatar) {
    final current = _profile;
    if (current == null) return;
    _profile = current.withAvatar(avatar);
    notifyListeners();
  }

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

  Future<bool> saveProfile({
    required int memberId,
    required MemberProfileChanges changes,
  }) {
    return _run(memberId, () async {
      _profile = await _updateProfile(memberId: memberId, changes: changes);
    });
  }

  /// Moves the member to the church they now attend.
  Future<bool> changeChurch({required int memberId, required int churchId}) {
    return saveProfile(
      memberId: memberId,
      changes: MemberProfileChanges.church(churchId),
    );
  }

  /// Sends the confirmation code; returns the pending change id, or null.
  Future<String?> requestContactChange({
    required int memberId,
    required MemberContactField field,
    required String value,
  }) async {
    String? changeId;
    final ok = await _run(memberId, () async {
      changeId = await _requestContactChange(field: field, value: value);
    });
    return ok ? changeId : null;
  }

  Future<bool> confirmContactChange({
    required int memberId,
    required String changeId,
    required String code,
  }) {
    return _run(memberId, () async {
      _profile = await _confirmContactChange(changeId: changeId, code: code);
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
