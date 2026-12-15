import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether a visitor closed the big "identify yourself" card on
/// the home screen (then they see a one-line version).
abstract final class HomeGuestPrefs {
  static const _key = 'home_guest_card_dismissed';

  static Future<bool> isDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> setDismissed(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
