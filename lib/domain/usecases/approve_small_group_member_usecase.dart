import 'package:injectable/injectable.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class ApproveSmallGroupMemberUseCase {
  final SmallGroupRepository _repository;
  const ApproveSmallGroupMemberUseCase(this._repository);

  Future<void> call({
    required int smallGroupId,
    required int targetMemberId,
    required int memberId,
  }) => _repository.approveMember(
        smallGroupId: smallGroupId,
        targetMemberId: targetMemberId,
        memberId: memberId,
      );
}
