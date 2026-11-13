import 'package:injectable/injectable.dart';
import '../../domain/repositories/push_notification_repository.dart';
import '../sources/remote/push_notification_remote_data_source.dart';

@LazySingleton(as: PushNotificationRepository)
class PushNotificationRepositoryImpl implements PushNotificationRepository {
  final PushNotificationRemoteDataSource _remoteDataSource;

  const PushNotificationRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    int? memberId,
    String? deviceName,
  }) {
    return _remoteDataSource.registerDeviceToken(
      token: token,
      platform: platform,
      memberId: memberId,
      deviceName: deviceName,
    );
  }

  @override
  Future<void> unregisterDeviceToken(String token) {
    return _remoteDataSource.unregisterDeviceToken(token);
  }
}
