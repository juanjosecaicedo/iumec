import 'package:injectable/injectable.dart';
import '../entities/sermon.dart';
import '../repositories/sermon_repository.dart';

@lazySingleton
class GetSermonSeriesUseCase {
  final SermonRepository _repository;
  const GetSermonSeriesUseCase(this._repository);

  Future<List<SermonSeries>> call({required int memberId}) =>
      _repository.getSeries(memberId: memberId);
}
