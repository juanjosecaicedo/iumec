import 'package:injectable/injectable.dart';
import '../entities/worship_song.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class CopyWorshipSongUseCase {
  final WorshipSongsRepository _repository;
  const CopyWorshipSongUseCase(this._repository);

  Future<WorshipSong> call(int id) => _repository.copySong(id);
}
