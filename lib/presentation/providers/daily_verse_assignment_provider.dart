import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/repositories/daily_verse_repository.dart';

/// The member's daily verse assignment (home and "Mis publicaciones"), the
/// answer to it, and a one-time notice when it stops being theirs.
@lazySingleton
class DailyVerseAssignmentProvider extends ChangeNotifier {
  final DailyVerseRepository _repository;

  DailyVerseAssignmentProvider(this._repository);

  static const _lastKey = 'daily_verse_last_assignment';

  DailyVerseMyAssignmentResponse? _response;
  int? _memberId, _churchId;
  String? _documentNumber, _error;
  bool _loading = false, _responding = false, _changed = false;

  DailyVerseMyAssignment? get assignment => _response?.hasAssignment == true ? _response?.assignment : null;
  DailyVerseConfig get config => _response?.config ?? const DailyVerseConfig();
  bool get loading => _loading;
  bool get responding => _responding;
  String? get error => _error;

  /// True once, after an assignment the member was working on went away.
  bool get assignmentChanged => _changed;

  Future<void> refresh({int? memberId, String? documentNumber, int? churchId}) async {
    (_memberId, _documentNumber, _churchId) = (memberId ?? _memberId, documentNumber ?? _documentNumber, churchId ?? _churchId);
    if (_memberId == null && (_documentNumber ?? '').isEmpty) return;
    (_loading, _error) = (true, null);
    notifyListeners();
    try {
      _response = await _repository.getMyAssignment(memberId: _memberId, documentNumber: _documentNumber, churchId: _churchId);
      await _trackChange();
    } on Failure catch (f) {
      _error = f.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Accepts ('accept') or declines ('reject') the invitation.
  Future<bool> respond(String decision, {String? reason}) async {
    final current = assignment;
    if (current == null || _responding) return false;
    _responding = true;
    notifyListeners();
    try {
      await _repository.respondAssignment(token: current.token, decision: decision, reason: reason);
      // Declining ends the assignment: that is no change to warn about.
      if (decision == 'reject') await _remember(null);
      return true;
    } on GoneFailure {
      await markGone();
      return false;
    } on Failure catch (f) {
      _error = f.message;
      return false;
    } finally {
      _responding = false;
      await refresh();
    }
  }

  Future<void> markGone() async {
    _response = null;
    _changed = true;
    await _remember(null);
    notifyListeners();
  }

  void dismissChange() {
    _changed = false;
    notifyListeners();
  }

  /// Remembers the open assignment across launches, to tell when it went away.
  Future<void> _trackChange() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(_lastKey);
    final now = assignment;
    if (last != null && (now == null || last.split(':').first != '${now.id}')) {
      // A sent verse that leaves the list was approved or published.
      _changed = !last.endsWith(':submitted');
    }
    await _remember(now == null ? null : '${now.id}:${now.status}');
  }

  Future<void> _remember(String? value) async {
    final prefs = await SharedPreferences.getInstance();
    value == null ? await prefs.remove(_lastKey) : await prefs.setString(_lastKey, value);
  }
}
