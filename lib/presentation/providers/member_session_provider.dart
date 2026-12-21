import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/di/reset_worship_providers.dart';
import '../../core/errors/failures.dart';
import '../../core/services/push_notification_service.dart';
import '../../data/models/member_profile_model.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/entities/member_settings.dart';
import '../../core/utils/member_token_storage.dart';
import '../../domain/repositories/member_auth_repository.dart';
import 'member_lookup_session.dart';

/// Single shared member session, so signing in once (document plus the code
/// sent by email) carries over to every member feature.
@lazySingleton
class MemberSessionProvider extends MemberLookupSession {
  final MemberAuthRepository _auth;
  final MemberTokenStorage _tokens;
  final PushNotificationService _pushNotifications;

  MemberSessionProvider(this._auth, this._tokens, this._pushNotifications) {
    _tokens.rejections.listen((_) => _forgetSession());
  }

  String? _challengeId;
  String? _codeRequestedFor;

  static const _profileKey = 'member_session_profile';
  static const _timestampKey = 'member_session_ts';

  MemberProfile? _profile;
  SessionStatus _status = SessionStatus.idle;
  String? _error;
  bool _initialized = false;

  MemberProfile? get profile => _profile;
  @override
  SessionStatus get status => _status;
  @override
  String? get error => _error;
  @override
  bool get isIdentified => _profile != null;
  @override
  bool get initialized => _initialized;
  @override
  String? get codeRequestedFor => _codeRequestedFor;

  @override
  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw != null && await _tokens.read() == null) {
      // Saved by a version that trusted the document alone.
      await _clearPrefs(prefs);
    } else if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _profile = MemberProfileModel.fromJson({'data': map});
      } catch (_) {
        await _clearPrefs(prefs);
      }
    }
    _initialized = true;
    _status = _profile != null ? SessionStatus.identified : SessionStatus.idle;
    _pushNotifications.syncMemberId(_profile?.id);
    notifyListeners();
  }

  @override
  Future<void> lookup(String documentNumber) => _attempt(() async {
        _challengeId = await _auth.requestCode(documentNumber);
        _codeRequestedFor = documentNumber;
        _status = SessionStatus.awaitingCode;
      });

  @override
  Future<void> verifyCode(String code) async {
    final challengeId = _challengeId;
    if (challengeId == null) return;
    await _attempt(() async {
      final signIn = await _auth.verifyCode(challengeId, code);
      if (_profile?.id != signIn.profile.id) resetWorshipProviders();
      // The token goes first: registering the device already needs it.
      await _tokens.save(signIn.token);
      _profile = signIn.profile;
      await _persistProfile(signIn.profile);
      _pushNotifications.syncMemberId(signIn.profile.id);
      _challengeId = null;
      _codeRequestedFor = null;
      _status = SessionStatus.identified;
    });
  }

  @override
  void cancelCode() {
    _challengeId = null;
    _codeRequestedFor = null;
    _error = null;
    _status = SessionStatus.idle;
    notifyListeners();
  }

  Future<void> _attempt(Future<void> Function() step) async {
    if (_status == SessionStatus.loading) return;
    _status = SessionStatus.loading;
    _error = null;
    notifyListeners();
    try {
      await step();
    } on Failure catch (f) {
      _fail(f.message);
    } catch (_) {
      _fail('Error inesperado. Intenta de nuevo.');
    } finally {
      notifyListeners();
    }
  }

  void _fail(String message) {
    _error = message;
    _status = _challengeId != null
        ? SessionStatus.awaitingCode
        : SessionStatus.error;
  }

  @override
  Future<void> clearSession() async {
    // Both calls need the token, so they happen before it is forgotten.
    if (await _tokens.read() != null) {
      await _pushNotifications.unregisterCurrentToken();
      try {
        await _auth.logout();
      } on Failure catch (_) {
        // Offline sign-out still forgets the token on this device.
      }
      await _tokens.clear();
    }
    await _forgetSession();
  }

  Future<void> _forgetSession() async {
    final prefs = await SharedPreferences.getInstance();
    await _clearPrefs(prefs);
    _profile = null;
    _challengeId = null;
    _codeRequestedFor = null;
    _status = SessionStatus.idle;
    _error = null;
    _pushNotifications.syncMemberId(null);
    resetWorshipProviders();
    notifyListeners();
  }

  Future<void> syncFromFullProfile(MemberFullProfile full) async {
    final current = _profile;
    if (current == null || current.id != full.id) return;
    final moved = full.churchId != null && full.churchId != current.churchId;
    _profile = MemberProfileModel(
      id: current.id,
      firstName: full.firstName,
      lastName: full.lastName,
      fullName: full.fullName.isNotEmpty
          ? full.fullName
          : '${full.firstName} ${full.lastName}'.trim(),
      email: full.email,
      phone: full.phone,
      documentType: full.documentType ?? current.documentType,
      documentNumber: full.documentNumber.isNotEmpty
          ? full.documentNumber
          : current.documentNumber,
      churchId: full.churchId ?? current.churchId,
      churchName: full.churchName.isNotEmpty
          ? full.churchName
          : current.churchName,
      // A new church brings its own location; otherwise keep what we had.
      churchAddress: moved ? full.churchAddress : current.churchAddress,
      churchCity: moved ? full.churchCity : current.churchCity,
      churchLatitude: moved ? full.churchLatitude : current.churchLatitude,
      churchLongitude: moved ? full.churchLongitude : current.churchLongitude,
      avatarUrl: full.avatar.hasImage ? full.avatar.url : null,
      avatarColor: full.avatar.color,
    );
    await _persistProfile(_profile!);
    notifyListeners();
  }

  Future<void> _persistProfile(MemberProfile p) async {
    final prefs = await SharedPreferences.getInstance();
    final map = {
      'id': p.id,
      'first_name': p.firstName,
      'last_name': p.lastName,
      'full_name': p.fullName,
      'email': p.email,
      'phone': p.phone,
      'document_type': p.documentType,
      'document_number': p.documentNumber,
      'church_id': p.churchId,
      'church_name': p.churchName,
      'church_address': p.churchAddress,
      'church_city': p.churchCity,
      'church_latitude': p.churchLatitude,
      'church_longitude': p.churchLongitude,
      'avatar_url': p.avatarUrl,
      'avatar_color': p.avatarColor,
    };
    await prefs.setString(_profileKey, jsonEncode(map));
    await prefs.setInt(_timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _clearPrefs(SharedPreferences prefs) async {
    await prefs.remove(_profileKey);
    await prefs.remove(_timestampKey);
  }
}
