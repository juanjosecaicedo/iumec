import 'package:injectable/injectable.dart';
import '../entities/worship_song_preferences.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class SaveWorshipSongPreferencesUseCase {
  final WorshipSongsRepository _repository;
  const SaveWorshipSongPreferencesUseCase(this._repository);

  Future<void> call(int songId, WorshipSongPreferences prefs) =>
      _repository.saveSongPreferences(songId, prefs);
}
