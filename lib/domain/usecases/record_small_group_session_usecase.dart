import 'package:injectable/injectable.dart';
import '../entities/small_group.dart';
import '../repositories/small_group_repository.dart';

@lazySingleton
class RecordSmallGroupSessionUseCase {
  final SmallGroupRepository _repository;
  const RecordSmallGroupSessionUseCase(this._repository);

  Future<SmallGroupSessionItem> call(RecordSmallGroupSessionParams params) =>
      _repository.recordSession(params);
}
