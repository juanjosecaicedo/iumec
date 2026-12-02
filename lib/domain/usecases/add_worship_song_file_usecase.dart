import 'package:injectable/injectable.dart';
import '../entities/worship_song_file.dart';
import '../entities/worship_upload.dart';
import '../repositories/worship_songs_repository.dart';

/// Attaches a file ([file]) or a link ([url] with [name]) to a song.
@lazySingleton
class AddWorshipSongFileUseCase {
  final WorshipSongsRepository _repository;
  const AddWorshipSongFileUseCase(this._repository);

  Future<WorshipSongFile> call(
    int songId, {
    WorshipUpload? file,
    String? name,
    String? url,
  }) => _repository.addFile(songId, file: file, name: name, url: url);
}
