import 'package:injectable/injectable.dart';
import '../entities/worship_song_chart.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongChartUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongChartUseCase(this._repository);

  Future<WorshipSongChart> call(int songId, {String? key}) =>
      _repository.getChart(songId, key: key);
}
