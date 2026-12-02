import 'package:injectable/injectable.dart';
import '../entities/worship_song_file.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongFilesUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongFilesUseCase(this._repository);

  Future<List<WorshipSongFile>> call(int songId) =>
      _repository.getFiles(songId);
}
