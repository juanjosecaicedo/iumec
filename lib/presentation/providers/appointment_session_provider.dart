import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../data/models/member_profile_model.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/usecases/lookup_member_usecase.dart';

enum SessionStatus { idle, loading, identified, error }

class AppointmentSessionProvider extends ChangeNotifier {
  final LookupMemberUseCase _lookupMember;

  AppointmentSessionProvider(this._lookupMember);

  static const _profileKey = 'appointment_session_profile';
  static const _timestampKey = 'appointment_session_ts';
  static const _sessionTtlMinutes = 30;

  MemberProfile? _profile;
  SessionStatus _status = SessionStatus.idle;
  String? _error;
  bool _initialized = false;

  MemberProfile? get profile => _profile;
  SessionStatus get status => _status;
  String? get error => _error;
  bool get isIdentified => _profile != null;
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    final ts = prefs.getInt(_timestampKey);
    if (raw != null && ts != null) {
      final age = DateTime.now().millisecondsSinceEpoch - ts;
      if (age < _sessionTtlMinutes * 60 * 1000) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          _profile = MemberProfileModel.fromJson({'data': map});
        } catch (_) {
          await _clearPrefs(prefs);
        }
      } else {
        await _clearPrefs(prefs);
      }
    }
    _initialized = true;
    _status = _profile != null ? SessionStatus.identified : SessionStatus.idle;
    notifyListeners();
  }

  Future<void> lookup(String documentNumber) async {
    if (_status == SessionStatus.loading) return;
    _status = SessionStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _profile = await _lookupMember(documentNumber);
      await _persistProfile(_profile!);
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

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await _clearPrefs(prefs);
    _profile = null;
    _status = SessionStatus.idle;
    _error = null;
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
    };
    await prefs.setString(_profileKey, jsonEncode(map));
    await prefs.setInt(
        _timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _clearPrefs(SharedPreferences prefs) async {
    await prefs.remove(_profileKey);
    await prefs.remove(_timestampKey);
  }
}
