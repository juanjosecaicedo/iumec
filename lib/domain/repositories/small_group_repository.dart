import '../entities/small_group.dart';

abstract class SmallGroupRepository {
  Future<SmallGroupPage> getSmallGroups({
    required int memberId,
    bool mine = false,
    String? category,
    String? meetingDay,
    String? search,
    int page = 1,
    int perPage = 15,
  });

  Future<SmallGroup> getSmallGroupDetail({
    required int smallGroupId,
    required int memberId,
  });

  Future<SmallGroup> joinSmallGroup({
    required int smallGroupId,
    required int memberId,
  });

  Future<void> leaveSmallGroup({
    required int smallGroupId,
    required int memberId,
  });

  Future<void> approveMember({
    required int smallGroupId,
    required int targetMemberId,
    required int memberId,
  });

  Future<SmallGroupSessionItem> recordSession(
    RecordSmallGroupSessionParams params,
  );
}
