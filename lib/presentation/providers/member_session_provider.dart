import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../core/services/push_notification_service.dart';
import '../../data/models/member_profile_model.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/entities/member_settings.dart';
import '../../domain/usecases/lookup_member_usecase.dart';
import 'member_lookup_session.dart';

/// Single shared "identify yourself by document number" session, used by
/// both the appointments and attendance tabs so identifying once carries
/// over to the other feature instead of asking twice.
@lazySingleton
class MemberSessionProvider extends MemberLookupSession {
  final LookupMemberUseCase _lookupMember;
  final PushNotificationService _pushNotifications;

  MemberSessionProvider(this._lookupMember, this._pushNotifications);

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
  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw != null) {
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
  Future<void> lookup(String documentNumber) async {
    if (_status == SessionStatus.loading) return;
    _status = SessionStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _profile = await _lookupMember(documentNumber);
      await _persistProfile(_profile!);
      _pushNotifications.syncMemberId(_profile!.id);
      _status = SessionStatus.identified;
    } on NotFoundFailure catch (f) {
      _status = SessionStatus.error;
      _error = f.message;
    } on TooManyRequestsFailure catch (f) {
      _status = SessionStatus.error;
      _error = f.message;
    } on NetworkFailure catch (f) {
      _status = SessionStatus.error;
      _error = f.message;
    } on ServerFailure catch (f) {
      _status = SessionStatus.error;
      _error = f.message;
    } catch (_) {
      _status = SessionStatus.error;
      _error = 'Error inesperado. Intenta de nuevo.';
    } finally {
      notifyListeners();
    }
  }

  @override
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await _clearPrefs(prefs);
    _profile = null;
    _status = SessionStatus.idle;
    _error = null;
    _pushNotifications.syncMemberId(null);
    notifyListeners();
  }

  Future<void> syncFromFullProfile(MemberFullProfile full) async {
    final current = _profile;
    if (current == null || current.id != full.id) return;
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
      churchId: current.churchId,
      churchName: full.churchName.isNotEmpty
          ? full.churchName
          : current.churchName,
      churchAddress: current.churchAddress,
      churchCity: current.churchCity,
      churchLatitude: current.churchLatitude,
      churchLongitude: current.churchLongitude,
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
    };
    await prefs.setString(_profileKey, jsonEncode(map));
    await prefs.setInt(_timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _clearPrefs(SharedPreferences prefs) async {
    await prefs.remove(_profileKey);
    await prefs.remove(_timestampKey);
  }
}
