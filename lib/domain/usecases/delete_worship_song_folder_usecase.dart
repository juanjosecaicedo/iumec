import 'package:injectable/injectable.dart';
import '../repositories/worship_songs_repository.dart';

/// Deletes a folder. Its songs stay in the library.
@lazySingleton
class DeleteWorshipSongFolderUseCase {
  final WorshipSongsRepository _repository;
  const DeleteWorshipSongFolderUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteFolder(id);
}
