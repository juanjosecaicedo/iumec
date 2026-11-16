import 'package:injectable/injectable.dart';
import '../entities/small_group.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class GetSmallGroupDetailUseCase {
  final SmallGroupRepository _repository;
  const GetSmallGroupDetailUseCase(this._repository);

  Future<SmallGroup> call({
    required int smallGroupId,
    required int memberId,
  }) => _repository.getSmallGroupDetail(
        smallGroupId: smallGroupId,
        memberId: memberId,
      );
}
