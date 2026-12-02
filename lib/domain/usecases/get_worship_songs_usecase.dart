import 'package:injectable/injectable.dart';
import '../entities/worship_song.dart';
import '../entities/worship_song_filters.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongsUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongsUseCase(this._repository);

  Future<WorshipSongPage> call({
    required bool shared,
    bool saved = false,
    String? search,
    WorshipSongFilters filters = WorshipSongFilters.none,
    int page = 1,
    int perPage = 20,
  }) => _repository.getSongs(
    shared: shared,
    saved: saved,
    search: search,
    filters: filters,
    page: page,
    perPage: perPage,
  );
}
