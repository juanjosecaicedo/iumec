import 'package:injectable/injectable.dart';
import '../entities/worship_song.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongUseCase(this._repository);

  Future<WorshipSong> call(int id) => _repository.getSong(id);
}
