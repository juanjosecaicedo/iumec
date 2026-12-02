import 'package:injectable/injectable.dart';

import '../repositories/worship_songs_repository.dart';

@lazySingleton
class ResetWorshipSongPreferencesUseCase {
  final WorshipSongsRepository _repository;
  const ResetWorshipSongPreferencesUseCase(this._repository);

  Future<void> call(int songId) => _repository.resetSongPreferences(songId);
}
