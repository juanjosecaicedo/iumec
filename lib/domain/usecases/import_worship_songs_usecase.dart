import 'package:injectable/injectable.dart';
import '../entities/worship_upload.dart';
import '../repositories/worship_songs_repository.dart';

/// Creates songs from ChordPro, text or PDF files, optionally into a folder.
@lazySingleton
class ImportWorshipSongsUseCase {
  final WorshipSongsRepository _repository;
  const ImportWorshipSongsUseCase(this._repository);

  Future<WorshipSongImportResult> call(
    List<WorshipUpload> files, {
    int? folderId,
  }) => _repository.importSongs(files, folderId: folderId);
}
