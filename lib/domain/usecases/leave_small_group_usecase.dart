import 'package:injectable/injectable.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class LeaveSmallGroupUseCase {
  final SmallGroupRepository _repository;
  const LeaveSmallGroupUseCase(this._repository);

  Future<void> call({
    required int smallGroupId,
    required int memberId,
  }) => _repository.leaveSmallGroup(
        smallGroupId: smallGroupId,
        memberId: memberId,
      );
}
