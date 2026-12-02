import 'package:injectable/injectable.dart';
import '../entities/worship_song.dart';
import '../repositories/worship_songs_repository.dart';

/// Changes the key of a song for the whole team (needs the manage-songs ability).
@lazySingleton
class ChangeWorshipSongKeyUseCase {
  final WorshipSongsRepository _repository;
  const ChangeWorshipSongKeyUseCase(this._repository);

  Future<WorshipSong> call(int songId, String key) =>
      _repository.changeKey(songId, key);
}
