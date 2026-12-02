import 'package:injectable/injectable.dart';
import '../repositories/worship_songs_repository.dart';

/// Saves a song for quick access, or removes it. Personal to the member.
@lazySingleton
class SetWorshipSongFavoriteUseCase {
  final WorshipSongsRepository _repository;
  const SetWorshipSongFavoriteUseCase(this._repository);

  Future<void> call(int songId, bool favorite) =>
      _repository.setFavorite(songId, favorite);
}
