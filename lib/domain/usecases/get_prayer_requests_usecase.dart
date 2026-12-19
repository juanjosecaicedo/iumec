import 'package:injectable/injectable.dart';
import '../entities/prayer_request_page.dart';
import '../repositories/prayer_request_repository.dart';

class GetPrayerRequestsParams {
  final int memberId;
  final bool mine;
  final String? status;
  final String? search;
  final String? category;
  final int page;
  final int perPage;

  const GetPrayerRequestsParams({
    required this.memberId,
    this.mine = false,
    this.status,
    this.search,
    this.category,
    this.page = 1,
    this.perPage = 15,
  });
}

@lazySingleton
class GetPrayerRequestsUseCase {
  final PrayerRequestRepository _repository;
  const GetPrayerRequestsUseCase(this._repository);

  Future<PrayerRequestPage> call(GetPrayerRequestsParams params) =>
      _repository.getPrayerRequests(
        memberId: params.memberId,
        mine: params.mine,
        status: params.status,
        search: params.search,
        category: params.category,
        page: params.page,
        perPage: params.perPage,
      );
}
