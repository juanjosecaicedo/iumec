import '../entities/sermon.dart';

abstract class SermonRepository {
  Future<List<SermonSeries>> getSeries({required int memberId});
  Future<SermonPage> getSermons({
    required int memberId,
    int? seriesId,
    String? speaker,
    String? search,
    int page = 1,
    int perPage = 15,
  });
  Future<Sermon> getSermonDetail({
    required int sermonId,
    required int memberId,
  });
}
