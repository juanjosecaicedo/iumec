import 'package:shared_preferences/shared_preferences.dart';

/// Whether this device already went through the onboarding (finished or
/// skipped), and whether notifications were left off there.
abstract final class OnboardingPrefs {
  static const _done = 'onboarding_done_v1';
  static const _notificationsOff = 'onboarding_notifications_off';

  static Future<bool> isDone() async =>
      (await SharedPreferences.getInstance()).getBool(_done) ?? false;

  static Future<bool> notificationsOff() async =>
      (await SharedPreferences.getInstance()).getBool(_notificationsOff) ?? false;

  static Future<void> finish({required bool notificationsOn}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_done, true);
    await prefs.setBool(_notificationsOff, !notificationsOn);
  }
}
