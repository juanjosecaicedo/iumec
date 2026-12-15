import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/services/birthday_prefs.dart';
import '../../core/utils/birthday_utils.dart';
import '../../domain/usecases/get_member_full_profile_usecase.dart';

/// Whether today is the identified member's birthday, and whether they have
/// already seen the celebration or closed the home card today.
@lazySingleton
class MemberBirthdayProvider extends ChangeNotifier {
  final GetMemberFullProfileUseCase _getProfile;

  MemberBirthdayProvider(this._getProfile);

  String? _checkedKey;
  bool _isBirthday = false;
  bool _celebrated = false;
  bool _dismissed = false;

  bool get isBirthday => _isBirthday;

  /// True until the full-screen celebration has been shown today.
  bool get shouldCelebrate => _isBirthday && !_celebrated;

  /// True while the home card should show (today, not closed).
  bool get showCard => _isBirthday && !_dismissed;

  /// Checks once per member and day; quietly does nothing on errors.
  Future<void> check(int memberId) async {
    final today = dayKey(DateTime.now());
    final key = '$memberId@$today';
    if (_checkedKey == key) return;
    _checkedKey = key;
    try {
      final profile = await _getProfile(memberId: memberId);
      _isBirthday = isBirthdayOn(profile.birthDate, DateTime.now());
      _celebrated = await BirthdayPrefs.celebratedOn() == today;
      _dismissed = await BirthdayPrefs.dismissedOn() == today;
    } catch (e) {
      _checkedKey = null;
      _isBirthday = false;
      debugPrint('[MemberBirthday] $e');
    }
    notifyListeners();
  }

  Future<void> markCelebrated() async {
    _celebrated = true;
    notifyListeners();
    await BirthdayPrefs.setCelebratedOn(dayKey(DateTime.now()));
  }

  Future<void> dismissCard() async {
    _dismissed = true;
    notifyListeners();
    await BirthdayPrefs.setDismissedOn(dayKey(DateTime.now()));
  }

  /// Forget everything when the member signs out.
  void reset() {
    _checkedKey = null;
    _isBirthday = false;
    _celebrated = false;
    _dismissed = false;
    notifyListeners();
  }
}
