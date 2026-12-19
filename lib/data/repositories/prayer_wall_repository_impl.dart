import 'package:injectable/injectable.dart';
import '../../domain/entities/pray_queue.dart';
import '../../domain/entities/prayer_encouragement.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_request_update.dart';
import '../../domain/entities/prayer_wall_settings.dart';
import '../../domain/repositories/prayer_wall_repository.dart';
import '../sources/remote/prayer_wall_remote_data_source.dart';

@LazySingleton(as: PrayerWallRepository)
class PrayerWallRepositoryImpl implements PrayerWallRepository {
  final PrayerWallRemoteDataSource _remote;
  const PrayerWallRepositoryImpl(this._remote);

  @override
  Future<PrayerWallSettings> getSettings(int memberId) => _remote.getSettings(memberId);

  @override
  Future<PrayQueue> getQueue(int memberId, {int limit = 20}) => _remote.getQueue(memberId, limit: limit);

  @override
  Future<List<PrayerRequestUpdate>> getUpdates(int id, int memberId) => _remote.getUpdates(id, memberId);

  @override
  Future<List<PrayerEncouragement>> getEncouragements(int id, int memberId) =>
      _remote.getEncouragements(id, memberId);

  @override
  Future<PrayerRequestUpdate> postUpdate(int id, int memberId, String body) =>
      _remote.postUpdate(id, memberId, body);

  @override
  Future<PrayerEncouragement> postEncouragement(int id, int memberId, String body) =>
      _remote.postEncouragement(id, memberId, body);

  @override
  Future<PrayerRequest> renew(int id, int memberId) => _remote.renew(id, memberId);

  @override
  Future<PrayerRequest> archive(int id, int memberId) => _remote.archive(id, memberId);
}
