import 'package:injectable/injectable.dart';
import '../entities/worship_song_option.dart';
import '../repositories/worship_plan_repository.dart';

@lazySingleton
class SearchWorshipSongsUseCase {
  final WorshipPlanRepository _repository;
  const SearchWorshipSongsUseCase(this._repository);

  Future<List<WorshipSongOption>> call(String query) =>
      _repository.searchSongs(query);
}
