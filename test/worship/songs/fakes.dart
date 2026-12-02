import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/domain/entities/worship_member_preferences.dart';
import 'package:iumec/domain/entities/worship_song.dart';
import 'package:iumec/domain/entities/worship_song_chart.dart';
import 'package:iumec/domain/entities/worship_song_facets.dart';
import 'package:iumec/domain/entities/worship_song_file.dart';
import 'package:iumec/domain/entities/worship_song_filters.dart';
import 'package:iumec/domain/entities/worship_song_folder.dart';
import 'package:iumec/domain/entities/worship_upload.dart';
import 'package:iumec/domain/entities/worship_song_preferences.dart';
import 'package:iumec/domain/repositories/worship_access_repository.dart';
import 'package:iumec/domain/repositories/worship_songs_repository.dart';
import 'package:iumec/domain/usecases/change_worship_song_key_usecase.dart';
import 'package:iumec/domain/usecases/copy_worship_song_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_access_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_chart_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_facets_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_files_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_song_folder_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_folders_usecase.dart';
import 'package:iumec/domain/usecases/import_worship_songs_usecase.dart';
import 'package:iumec/domain/usecases/save_worship_song_folder_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_preferences_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_songs_usecase.dart';
import 'package:iumec/domain/usecases/reset_worship_song_preferences_usecase.dart';
import 'package:iumec/domain/usecases/save_worship_member_preferences_usecase.dart';
import 'package:iumec/domain/usecases/save_worship_song_preferences_usecase.dart';
import 'package:iumec/domain/usecases/save_worship_song_usecase.dart';
import 'package:iumec/domain/usecases/set_worship_song_favorite_usecase.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/providers/worship_chart_provider.dart';
import 'package:iumec/presentation/providers/worship_songs_provider.dart';

const sampleSong = WorshipSong(
  id: 1,
  churchId: 1,
  visibility: 'private',
  title: 'Sublime gracia',
  artist: 'John Newton',
  defaultKey: 'G',
  tempo: 72,
  timeSignature: '4/4',
  themes: ['Gracia'],
);

WorshipSongChart sampleChart({
  int capo = 0,
  String key = 'G',
  String view = 'both',
}) => WorshipSongChart(
  songId: 1,
  title: 'Sublime gracia',
  artist: 'John Newton',
  defaultKey: 'G',
  soundingKey: key,
  shapeKey: 'G',
  capo: capo,
  view: view,
  notation: 'american',
  compactView: false,
  twoColumns: false,
  fontSize: 19,
  lyricsWeight: 'regular',
  chordsWeight: 'bold',
  content: '[Verso 1]\n[G]Sublime [C]gracia\nque a un [D]infeliz',
);

class FakeSongsRepository implements WorshipSongsRepository {
  List<WorshipSong> songs = [sampleSong];
  Object? listError;
  Object? copyError;
  Object? chartKeyError;
  final chartKeys = <String?>[];
  final savedSongPrefs = <WorshipSongPreferences>[];
  final savedMemberPrefs = <WorshipMemberPreferences>[];
  int resets = 0;
  WorshipSongPreferences prefs = const WorshipSongPreferences(capo: 0);
  List<WorshipSongFile> files = const [];
  String? lastScope;
  bool lastSaved = false;
  String? lastSearch;
  Object? favoriteError;
  final favorites = <(int, bool)>[];
  final teamKeys = <String>[];
  List<WorshipSongFolder> folders = const [
    WorshipSongFolder(id: 3, name: 'Navidad', songsCount: 2),
  ];
  WorshipSongFilters lastFilters = WorshipSongFilters.none;
  final facetScopes = <String>[];
  WorshipSongFacets facets = const WorshipSongFacets(
    keys: ['C', 'G'],
    themes: ['Gracia'],
    churches: [WorshipSourceChurch(id: 7, name: 'Norte')],
    tempoMin: 60,
    tempoMax: 120,
  );

  @override
  Future<WorshipSongPage> getSongs({
    required bool shared,
    bool saved = false,
    String? search,
    WorshipSongFilters filters = WorshipSongFilters.none,
    int page = 1,
    int perPage = 20,
  }) async {
    if (listError != null) throw listError!;
    lastScope = shared ? 'shared' : 'own';
    lastSaved = saved;
    lastSearch = search;
    lastFilters = filters;
    return WorshipSongPage(
      items: songs,
      currentPage: 1,
      lastPage: 1,
      total: songs.length,
    );
  }

  @override
  Future<WorshipSongFacets> getFacets({required bool shared}) async {
    facetScopes.add(shared ? 'shared' : 'own');
    return facets;
  }

  @override
  Future<WorshipSong> getSong(int id) async => sampleSong;

  @override
  Future<WorshipSong> copySong(int id) async {
    if (copyError != null) throw copyError!;
    return sampleSong;
  }

  @override
  Future<WorshipSong> saveSong(WorshipSongDraft draft, {int? id}) async =>
      sampleSong;

  @override
  Future<WorshipSongChart> getChart(int songId, {String? key}) async {
    chartKeys.add(key);
    if (key != null && chartKeyError != null) throw chartKeyError!;
    final last = savedSongPrefs.isEmpty ? null : savedSongPrefs.last;
    return sampleChart(capo: last?.capo ?? 0, key: key ?? last?.key ?? 'G');
  }

  @override
  Future<List<WorshipSongFile>> getFiles(int songId) async => files;

  @override
  Future<WorshipSongPreferences> getSongPreferences(int songId) async => prefs;

  @override
  Future<void> saveSongPreferences(
    int songId,
    WorshipSongPreferences p,
  ) async => savedSongPrefs.add(p);

  @override
  Future<void> resetSongPreferences(int songId) async => resets++;

  @override
  Future<void> saveMemberPreferences(WorshipMemberPreferences p) async =>
      savedMemberPrefs.add(p);

  @override
  Future<void> setFavorite(int songId, bool favorite) async {
    if (favoriteError != null) throw favoriteError!;
    favorites.add((songId, favorite));
  }

  @override
  Future<List<WorshipSongFolder>> getFolders() async => folders;

  @override
  Future<WorshipSong> changeKey(int songId, String key) async {
    teamKeys.add(key);
    return sampleSong;
  }

  final uploads = <String>[];
  final savedFolders = <(String, int?)>[];
  int? lastImportFolder;

  @override
  Future<WorshipSongFile> addFile(
    int songId, {
    WorshipUpload? file,
    String? name,
    String? url,
  }) async {
    uploads.add(file?.name ?? url ?? '');
    return WorshipSongFile(
      id: 90 + uploads.length,
      kind: file == null ? 'link' : 'audio',
      name: name ?? file!.name,
      url: url,
    );
  }

  @override
  Future<WorshipSongFile> renameFile(int fileId, String name, {String? url}) async =>
      WorshipSongFile(id: fileId, kind: 'document', name: name);

  @override
  Future<void> deleteFile(int fileId) async {}

  @override
  Future<WorshipSongImportResult> importSongs(
    List<WorshipUpload> files, {
    int? folderId,
  }) async {
    lastImportFolder = folderId;
    return WorshipSongImportResult(imported: files.length - 1, invalid: [files.last.name]);
  }

  @override
  Future<WorshipSongFolder> saveFolder(String name, {int? id}) async {
    savedFolders.add((name, id));
    return WorshipSongFolder(id: id ?? 4, name: name);
  }

  @override
  Future<void> deleteFolder(int id) async =>
      folders = folders.where((f) => f.id != id).toList();
}

WorshipSongsProvider songsProvider(FakeSongsRepository r) =>
    WorshipSongsProvider(
      GetWorshipSongsUseCase(r),
      GetWorshipSongUseCase(r),
      CopyWorshipSongUseCase(r),
      SaveWorshipSongUseCase(r),
      GetWorshipSongFacetsUseCase(r),
      SetWorshipSongFavoriteUseCase(r),
      GetWorshipSongFoldersUseCase(r),
      SaveWorshipSongFolderUseCase(r),
      DeleteWorshipSongFolderUseCase(r),
      ImportWorshipSongsUseCase(r),
    );

WorshipChartProvider chartProvider(FakeSongsRepository r) =>
    WorshipChartProvider(
      GetWorshipSongChartUseCase(r),
      GetWorshipSongUseCase(r),
      GetWorshipSongFilesUseCase(r),
      GetWorshipSongPreferencesUseCase(r),
      SaveWorshipSongPreferencesUseCase(r),
      SaveWorshipMemberPreferencesUseCase(r),
      ResetWorshipSongPreferencesUseCase(r),
      ChangeWorshipSongKeyUseCase(r),
    );

class _AccessRepo implements WorshipAccessRepository {
  final Set<WorshipAbility> abilities;
  _AccessRepo(this.abilities);

  @override
  Future<WorshipAccessInfo> getAccess() async =>
      WorshipAccessInfo(hasAccess: true, abilities: abilities);
}

Future<WorshipAccessProvider> accessProvider(
  Set<WorshipAbility> abilities,
) async {
  final p = WorshipAccessProvider(
    GetWorshipAccessUseCase(_AccessRepo(abilities)),
  );
  await p.load();
  return p;
}
