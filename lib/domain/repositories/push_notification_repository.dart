abstract class PushNotificationRepository {
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    int? memberId,
    String? deviceName,
  });

  Future<void> unregisterDeviceToken(String token);
}
