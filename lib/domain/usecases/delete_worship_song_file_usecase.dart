import 'package:injectable/injectable.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class DeleteWorshipSongFileUseCase {
  final WorshipSongsRepository _repository;
  const DeleteWorshipSongFileUseCase(this._repository);

  Future<void> call(int fileId) => _repository.deleteFile(fileId);
}
