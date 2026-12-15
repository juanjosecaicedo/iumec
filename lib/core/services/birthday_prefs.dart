import 'package:shared_preferences/shared_preferences.dart';

/// What the member already saw of their birthday greeting, per day: the
/// full-screen celebration (once) and the home card (until they close it).
abstract final class BirthdayPrefs {
  static const _celebrated = 'birthday_celebrated_on';
  static const _dismissed = 'birthday_card_dismissed_on';

  static Future<String?> celebratedOn() async =>
      (await SharedPreferences.getInstance()).getString(_celebrated);

  static Future<String?> dismissedOn() async =>
      (await SharedPreferences.getInstance()).getString(_dismissed);

  static Future<void> setCelebratedOn(String day) async =>
      (await SharedPreferences.getInstance()).setString(_celebrated, day);

  static Future<void> setDismissedOn(String day) async =>
      (await SharedPreferences.getInstance()).setString(_dismissed, day);
}
