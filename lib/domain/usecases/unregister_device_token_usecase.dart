import 'package:injectable/injectable.dart';
import '../repositories/push_notification_repository.dart';

@lazySingleton
class UnregisterDeviceTokenUseCase {
  final PushNotificationRepository _repository;

  const UnregisterDeviceTokenUseCase(this._repository);

  Future<void> call(String token) {
    return _repository.unregisterDeviceToken(token);
  }
}
