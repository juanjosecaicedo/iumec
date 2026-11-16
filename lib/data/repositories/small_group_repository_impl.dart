import 'package:injectable/injectable.dart';
import '../../domain/entities/small_group.dart';
import '../../domain/repositories/small_group_repository.dart';
import '../sources/remote/small_group_remote_data_source.dart';

@LazySingleton(as: SmallGroupRepository)
class SmallGroupRepositoryImpl implements SmallGroupRepository {
  final SmallGroupRemoteDataSource _remote;
  const SmallGroupRepositoryImpl(this._remote);

  @override
  Future<SmallGroupPage> getSmallGroups({
    required int memberId,
    bool mine = false,
    String? category,
    String? meetingDay,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _remote.getSmallGroups(
        memberId: memberId,
        mine: mine,
        category: category,
        meetingDay: meetingDay,
        search: search,
        page: page,
        perPage: perPage,
      );

  @override
  Future<SmallGroup> getSmallGroupDetail({
    required int smallGroupId,
    required int memberId,
  }) => _remote.getSmallGroupDetail(
        smallGroupId: smallGroupId,
        memberId: memberId,
      );

  @override
  Future<SmallGroup> joinSmallGroup({
    required int smallGroupId,
    required int memberId,
  }) => _remote.joinSmallGroup(smallGroupId: smallGroupId, memberId: memberId);

  @override
  Future<void> leaveSmallGroup({
    required int smallGroupId,
    required int memberId,
  }) => _remote.leaveSmallGroup(smallGroupId: smallGroupId, memberId: memberId);

  @override
  Future<void> approveMember({
    required int smallGroupId,
    required int targetMemberId,
    required int memberId,
  }) => _remote.approveMember(
        smallGroupId: smallGroupId,
        targetMemberId: targetMemberId,
        memberId: memberId,
      );

  @override
  Future<SmallGroupSessionItem> recordSession(
    RecordSmallGroupSessionParams params,
  ) => _remote.recordSession(params);
}
