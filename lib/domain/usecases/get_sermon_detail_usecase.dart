import 'package:injectable/injectable.dart';
import '../entities/sermon.dart';
import '../repositories/sermon_repository.dart';

@lazySingleton
class GetSermonDetailUseCase {
  final SermonRepository _repository;
  const GetSermonDetailUseCase(this._repository);

  Future<Sermon> call({required int sermonId, required int memberId}) =>
      _repository.getSermonDetail(sermonId: sermonId, memberId: memberId);
}
