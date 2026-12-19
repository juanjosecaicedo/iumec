import '../entities/create_prayer_request_params.dart';
import '../entities/prayer_request.dart';
import '../entities/prayer_request_page.dart';

abstract class PrayerRequestRepository {
  Future<PrayerRequestPage> getPrayerRequests({
    required int memberId,
    bool mine = false,
    String? status,
    String? search,
    String? category,
    int page = 1,
    int perPage = 15,
  });

  Future<PrayerRequest> createPrayerRequest(CreatePrayerRequestParams params);

  Future<PrayerRequest> togglePray({
    required int id,
    required int memberId,
  });

  Future<PrayerRequest> markAnswered({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  });
}
