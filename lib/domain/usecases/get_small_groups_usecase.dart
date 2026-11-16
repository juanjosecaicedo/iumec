import 'package:injectable/injectable.dart';
import '../entities/small_group.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class GetSmallGroupsUseCase {
  final SmallGroupRepository _repository;
  const GetSmallGroupsUseCase(this._repository);

  Future<SmallGroupPage> call({
    required int memberId,
    bool mine = false,
    String? category,
    String? meetingDay,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _repository.getSmallGroups(
        memberId: memberId,
        mine: mine,
        category: category,
        meetingDay: meetingDay,
        search: search,
        page: page,
        perPage: perPage,
      );
}
