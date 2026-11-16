import 'package:injectable/injectable.dart';
import '../entities/small_group.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class JoinSmallGroupUseCase {
  final SmallGroupRepository _repository;
  const JoinSmallGroupUseCase(this._repository);

  Future<SmallGroup> call({
    required int smallGroupId,
    required int memberId,
  }) => _repository.joinSmallGroup(
        smallGroupId: smallGroupId,
        memberId: memberId,
      );
}
