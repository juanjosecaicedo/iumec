import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member_avatar.dart';
import '../../domain/usecases/choose_avatar_initials_usecase.dart';
import '../../domain/usecases/choose_avatar_preset_usecase.dart';
import '../../domain/usecases/get_avatar_presets_usecase.dart';
import '../../domain/usecases/remove_member_avatar_usecase.dart';
import '../../domain/usecases/upload_avatar_photo_usecase.dart';
import 'member_session_provider.dart';
import 'member_settings_provider.dart';

/// The avatar pack and the member's choice of picture. A new picture shows at
/// once in the profile and, through the session, everywhere else.
@lazySingleton
class MemberAvatarProvider extends ChangeNotifier {
  final GetAvatarPresetsUseCase _getPresets;
  final ChooseAvatarPresetUseCase _choosePreset;
  final ChooseAvatarInitialsUseCase _chooseInitials;
  final UploadAvatarPhotoUseCase _uploadPhoto;
  final RemoveMemberAvatarUseCase _remove;
  final MemberSettingsProvider _settings;
  final MemberSessionProvider _session;

  MemberAvatarProvider(
    this._getPresets,
    this._choosePreset,
    this._chooseInitials,
    this._uploadPhoto,
    this._remove,
    this._settings,
    this._session,
  );

  List<AvatarPreset> _presets = const [];
  bool _loadingPresets = false;
  bool _saving = false;
  String? _error;

  List<AvatarPreset> get presets => _presets;
  bool get loadingPresets => _loadingPresets;
  bool get saving => _saving;
  String? get error => _error;

  Future<void> loadPresets() async {
    if (_loadingPresets || _presets.isNotEmpty) return;
    _loadingPresets = true;
    _error = null;
    notifyListeners();
    try {
      _presets = await _getPresets();
    } on Failure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'No se pudieron cargar los avatares.';
    } finally {
      _loadingPresets = false;
      notifyListeners();
    }
  }

  /// The picture shown now, which the cache drops once a new one is saved.
  String? get _previousUrl => _settings.profile?.avatar.url;

  Future<bool> choosePreset(int memberId, String preset) =>
      _save(() => _choosePreset(memberId: memberId, preset: preset, previousUrl: _previousUrl));

  Future<bool> chooseInitials(int memberId, String color) =>
      _save(() => _chooseInitials(memberId: memberId, color: color, previousUrl: _previousUrl));

  Future<bool> uploadPhoto(int memberId, AvatarPhoto photo) =>
      _save(() => _uploadPhoto(memberId: memberId, photo: photo, previousUrl: _previousUrl));

  Future<bool> remove(int memberId) => _save(() => _remove(memberId: memberId, previousUrl: _previousUrl));

  Future<bool> _save(Future<MemberAvatar> Function() action) async {
    if (_saving) return false;
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      _settings.applyAvatar(await action());
      final profile = _settings.profile;
      if (profile != null) await _session.syncFromFullProfile(profile);
      return true;
    } on Failure catch (f) {
      _error = f.message;
      return false;
    } catch (_) {
      _error = 'No se pudo guardar tu imagen de perfil.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
