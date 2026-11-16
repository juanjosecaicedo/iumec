import 'package:injectable/injectable.dart';
import '../entities/sermon.dart';
import '../repositories/sermon_repository.dart';

@lazySingleton
class GetSermonsUseCase {
  final SermonRepository _repository;
  const GetSermonsUseCase(this._repository);

  Future<SermonPage> call({
    required int memberId,
    int? seriesId,
    String? speaker,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _repository.getSermons(
        memberId: memberId,
        seriesId: seriesId,
        speaker: speaker,
        search: search,
        page: page,
        perPage: perPage,
      );
}
