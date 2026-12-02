import 'package:injectable/injectable.dart';
import '../entities/worship_song_file.dart';
import '../repositories/worship_songs_repository.dart';

/// Renames a file; a link may also change its address.
@lazySingleton
class RenameWorshipSongFileUseCase {
  final WorshipSongsRepository _repository;
  const RenameWorshipSongFileUseCase(this._repository);

  Future<WorshipSongFile> call(int fileId, String name, {String? url}) =>
      _repository.renameFile(fileId, name, url: url);
}
