import '../entities/worship_member_preferences.dart';
import '../entities/worship_song.dart';
import '../entities/worship_song_chart.dart';
import '../entities/worship_song_facets.dart';
import '../entities/worship_song_file.dart';
import '../entities/worship_song_filters.dart';
import '../entities/worship_song_folder.dart';
import '../entities/worship_song_preferences.dart';

abstract class WorshipSongsRepository {
  Future<WorshipSongPage> getSongs({
    required bool shared,
    bool saved = false,
    String? search,
    WorshipSongFilters filters = WorshipSongFilters.none,
    int page = 1,
    int perPage = 20,
  });
  Future<WorshipSongFacets> getFacets({required bool shared});
  Future<WorshipSong> getSong(int id);
  Future<WorshipSong> copySong(int id);
  Future<WorshipSong> saveSong(WorshipSongDraft draft, {int? id});
  Future<WorshipSongChart> getChart(int songId, {String? key});
  Future<List<WorshipSongFile>> getFiles(int songId);
  Future<WorshipSongPreferences> getSongPreferences(int songId);
  Future<void> saveSongPreferences(int songId, WorshipSongPreferences prefs);
  Future<void> resetSongPreferences(int songId);
  Future<void> saveMemberPreferences(WorshipMemberPreferences prefs);
  Future<void> setFavorite(int songId, bool favorite);
  Future<List<WorshipSongFolder>> getFolders();
  Future<WorshipSong> changeKey(int songId, String key);
}
