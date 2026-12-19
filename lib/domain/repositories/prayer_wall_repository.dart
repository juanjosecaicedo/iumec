import '../entities/pray_queue.dart';
import '../entities/prayer_encouragement.dart';
import '../entities/prayer_request.dart';
import '../entities/prayer_request_update.dart';
import '../entities/prayer_wall_settings.dart';

abstract class PrayerWallRepository {
  Future<PrayerWallSettings> getSettings(int memberId);
  Future<PrayQueue> getQueue(int memberId, {int limit = 20});
  Future<List<PrayerRequestUpdate>> getUpdates(int id, int memberId);
  Future<List<PrayerEncouragement>> getEncouragements(int id, int memberId);
  Future<PrayerRequestUpdate> postUpdate(int id, int memberId, String body);
  Future<PrayerEncouragement> postEncouragement(int id, int memberId, String body);
  Future<PrayerRequest> renew(int id, int memberId);
  Future<PrayerRequest> archive(int id, int memberId);
}
