import 'package:injectable/injectable.dart';
import '../../domain/entities/sermon.dart';
import '../../domain/repositories/sermon_repository.dart';
import '../sources/remote/sermon_remote_data_source.dart';

@LazySingleton(as: SermonRepository)
class SermonRepositoryImpl implements SermonRepository {
  final SermonRemoteDataSource _remote;
  const SermonRepositoryImpl(this._remote);

  @override
  Future<List<SermonSeries>> getSeries({required int memberId}) =>
      _remote.getSeries(memberId: memberId);

  @override
  Future<SermonPage> getSermons({
    required int memberId,
    int? seriesId,
    String? speaker,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _remote.getSermons(
        memberId: memberId,
        seriesId: seriesId,
        speaker: speaker,
        search: search,
        page: page,
        perPage: perPage,
      );

  @override
  Future<Sermon> getSermonDetail({
    required int sermonId,
    required int memberId,
  }) => _remote.getSermonDetail(sermonId: sermonId, memberId: memberId);
}
