import 'package:injectable/injectable.dart';
import '../../domain/entities/create_prayer_request_params.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_request_page.dart';
import '../../domain/repositories/prayer_request_repository.dart';
import '../sources/remote/prayer_request_remote_data_source.dart';

@LazySingleton(as: PrayerRequestRepository)
class PrayerRequestRepositoryImpl implements PrayerRequestRepository {
  final PrayerRequestRemoteDataSource _remote;
  const PrayerRequestRepositoryImpl(this._remote);

  @override
  Future<PrayerRequestPage> getPrayerRequests({
    required int memberId,
    bool mine = false,
    String? status,
    String? search,
    String? category,
    int page = 1,
    int perPage = 15,
  }) => _remote.getPrayerRequests(
        memberId: memberId,
        mine: mine,
        status: status,
        search: search,
        category: category,
        page: page,
        perPage: perPage,
      );

  @override
  Future<PrayerRequest> createPrayerRequest(CreatePrayerRequestParams params) =>
      _remote.createPrayerRequest(params);

  @override
  Future<PrayerRequest> togglePray({
    required int id,
    required int memberId,
  }) => _remote.togglePray(id: id, memberId: memberId);

  @override
  Future<PrayerRequest> markAnswered({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  }) => _remote.markAnswered(
        id: id,
        memberId: memberId,
        answeredNote: answeredNote,
        shareAsTestimony: shareAsTestimony,
        testimonyAnonymous: testimonyAnonymous,
      );
}
