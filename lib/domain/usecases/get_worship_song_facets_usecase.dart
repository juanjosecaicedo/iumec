import 'package:injectable/injectable.dart';
import '../entities/worship_song_facets.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongFacetsUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongFacetsUseCase(this._repository);

  Future<WorshipSongFacets> call({required bool shared}) =>
      _repository.getFacets(shared: shared);
}
