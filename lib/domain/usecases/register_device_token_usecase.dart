import 'package:injectable/injectable.dart';
import '../repositories/push_notification_repository.dart';

@lazySingleton
class RegisterDeviceTokenUseCase {
  final PushNotificationRepository _repository;

  const RegisterDeviceTokenUseCase(this._repository);

  Future<void> call({
    required String token,
    required String platform,
    int? memberId,
    String? deviceName,
  }) {
    return _repository.registerDeviceToken(
      token: token,
      platform: platform,
      memberId: memberId,
      deviceName: deviceName,
    );
  }
}
