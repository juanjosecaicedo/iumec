import 'package:injectable/injectable.dart';
import '../entities/worship_song_preferences.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongPreferencesUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongPreferencesUseCase(this._repository);

  Future<WorshipSongPreferences> call(int songId) =>
      _repository.getSongPreferences(songId);
}
