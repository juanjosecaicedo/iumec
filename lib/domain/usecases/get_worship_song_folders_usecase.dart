import 'package:injectable/injectable.dart';
import '../entities/worship_song_folder.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class GetWorshipSongFoldersUseCase {
  final WorshipSongsRepository _repository;
  const GetWorshipSongFoldersUseCase(this._repository);

  Future<List<WorshipSongFolder>> call() => _repository.getFolders();
}
