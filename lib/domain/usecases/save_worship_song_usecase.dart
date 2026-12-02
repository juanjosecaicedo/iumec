import 'package:injectable/injectable.dart';
import '../entities/worship_song.dart';
import '../repositories/worship_songs_repository.dart';

@lazySingleton
class SaveWorshipSongUseCase {
  final WorshipSongsRepository _repository;
  const SaveWorshipSongUseCase(this._repository);

  Future<WorshipSong> call(WorshipSongDraft draft, {int? id}) =>
      _repository.saveSong(draft, id: id);
}
