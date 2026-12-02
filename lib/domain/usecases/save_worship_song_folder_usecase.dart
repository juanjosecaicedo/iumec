import 'package:injectable/injectable.dart';
import '../entities/worship_song_folder.dart';
import '../repositories/worship_songs_repository.dart';

/// Creates a folder, or renames it when [id] is given.
@lazySingleton
class SaveWorshipSongFolderUseCase {
  final WorshipSongsRepository _repository;
  const SaveWorshipSongFolderUseCase(this._repository);

  Future<WorshipSongFolder> call(String name, {int? id}) =>
      _repository.saveFolder(name, id: id);
}
