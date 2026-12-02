import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_member_preferences.dart';
import '../../domain/entities/worship_song.dart';
import '../../domain/entities/worship_song_chart.dart';
import '../../domain/entities/worship_song_facets.dart';
import '../../domain/entities/worship_song_file.dart';
import '../../domain/entities/worship_song_filters.dart';
import '../../domain/entities/worship_song_folder.dart';
import '../../domain/entities/worship_song_preferences.dart';
import '../../domain/repositories/worship_songs_repository.dart';
import '../sources/remote/worship_songs_remote_data_source.dart';

@LazySingleton(as: WorshipSongsRepository)
class WorshipSongsRepositoryImpl implements WorshipSongsRepository {
  final WorshipSongsRemoteDataSource _source;
  const WorshipSongsRepositoryImpl(this._source);

  @override
  Future<WorshipSongPage> getSongs({
    required bool shared,
    bool saved = false,
    String? search,
    WorshipSongFilters filters = WorshipSongFilters.none,
    int page = 1,
    int perPage = 20,
  }) => _source.getSongs(
    shared: shared,
    saved: saved,
    search: search,
    filters: filters,
    page: page,
    perPage: perPage,
  );

  @override
  Future<WorshipSongFacets> getFacets({required bool shared}) =>
      _source.getFacets(shared: shared);

  @override
  Future<WorshipSong> getSong(int id) => _source.getSong(id);

  @override
  Future<WorshipSong> copySong(int id) => _source.copySong(id);

  @override
  Future<WorshipSong> saveSong(WorshipSongDraft draft, {int? id}) =>
      _source.saveSong(draft, id: id);

  @override
  Future<WorshipSongChart> getChart(int songId, {String? key}) =>
      _source.getChart(songId, key: key);

  @override
  Future<List<WorshipSongFile>> getFiles(int songId) =>
      _source.getFiles(songId);

  @override
  Future<WorshipSongPreferences> getSongPreferences(int songId) =>
      _source.getSongPreferences(songId);

  @override
  Future<void> saveSongPreferences(int songId, WorshipSongPreferences prefs) =>
      _source.saveSongPreferences(songId, prefs);

  @override
  Future<void> resetSongPreferences(int songId) =>
      _source.resetSongPreferences(songId);

  @override
  Future<void> saveMemberPreferences(WorshipMemberPreferences prefs) =>
      _source.saveMemberPreferences(prefs);

  @override
  Future<void> setFavorite(int songId, bool favorite) =>
      _source.setFavorite(songId, favorite);

  @override
  Future<List<WorshipSongFolder>> getFolders() => _source.getFolders();

  @override
  Future<WorshipSong> changeKey(int songId, String key) =>
      _source.changeKey(songId, key);
}
