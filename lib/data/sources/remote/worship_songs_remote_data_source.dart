import 'package:injectable/injectable.dart';
import '../../../domain/entities/worship_member_preferences.dart';
import '../../../domain/entities/worship_song.dart';
import '../../../domain/entities/worship_song_preferences.dart';
import '../../../domain/entities/worship_song_filters.dart';
import '../../../domain/entities/worship_song_folder.dart';
import '../../../domain/entities/worship_upload.dart';
import '../../models/worship_json.dart';
import '../../models/worship_preferences_model.dart';
import '../../models/worship_song_chart_model.dart';
import '../../models/worship_song_facets_model.dart';
import '../../models/worship_song_file_model.dart';
import '../../models/worship_song_folder_model.dart';
import '../../models/worship_song_model.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipSongsRemoteDataSource {
  final WorshipApi _api;
  const WorshipSongsRemoteDataSource(this._api);

  Future<WorshipSongPageModel> getSongs({
    required bool shared,
    bool saved = false,
    String? search,
    WorshipSongFilters filters = WorshipSongFilters.none,
    int page = 1,
    int perPage = 20,
  }) async {
    final json = await _api.get(
      'worship/songs',
      query: {
        'scope': shared ? 'shared' : 'own',
        'page': '$page',
        'per_page': '$perPage',
        if (saved && !shared) 'favorites': '1',
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        ...filters.toQuery(shared: shared),
      },
    );
    return WorshipSongPageModel.fromJson(json);
  }

  Future<WorshipSongFacetsModel> getFacets({required bool shared}) async =>
      WorshipSongFacetsModel.fromJson(
        await _api.get(
          'worship/songs/facets',
          query: {'scope': shared ? 'shared' : 'own'},
        ),
      );

  Future<WorshipSongModel> getSong(int id) async =>
      WorshipSongModel.fromJson(await _api.get('worship/songs/$id'));

  Future<WorshipSongModel> copySong(int id) async =>
      WorshipSongModel.fromJson(await _api.post('worship/songs/$id/copy'));

  Future<WorshipSongModel> saveSong(WorshipSongDraft draft, {int? id}) async {
    final body = WorshipSongModel.draftToJson(draft);
    final json = id == null
        ? await _api.post('worship/songs', body: body)
        : await _api.patch('worship/songs/$id', body: body);
    return WorshipSongModel.fromJson(json);
  }

  Future<WorshipSongChartModel> getChart(int songId, {String? key}) async =>
      WorshipSongChartModel.fromJson(
        await _api.get(
          'worship/songs/$songId/chart',
          query: key == null ? null : {'key': key},
        ),
      );

  Future<List<WorshipSongFileModel>> getFiles(int songId) async {
    final json = await _api.get('worship/songs/$songId/files');
    return WorshipSongFileModel.listFromJson(json).cast<WorshipSongFileModel>();
  }

  Future<WorshipSongPreferences> getSongPreferences(int songId) async =>
      WorshipPreferencesModel.songFromJson(
        await _api.get('worship/songs/$songId/preferences'),
      );

  Future<void> saveSongPreferences(int songId, WorshipSongPreferences p) =>
      _api.put(
        'worship/songs/$songId/preferences',
        body: WorshipPreferencesModel.songToJson(p),
      );

  Future<void> resetSongPreferences(int songId) =>
      _api.delete('worship/songs/$songId/preferences');

  Future<void> saveMemberPreferences(WorshipMemberPreferences p) => _api.put(
    'worship/me/preferences',
    body: WorshipPreferencesModel.memberToJson(p),
  );

  Future<void> setFavorite(int songId, bool favorite) => favorite
      ? _api.put('worship/songs/$songId/favorite')
      : _api.delete('worship/songs/$songId/favorite');

  Future<List<WorshipSongFolder>> getFolders() async =>
      WorshipSongFolderModel.listFromJson(
        await _api.get('worship/song-folders'),
      );

  Future<WorshipSongFileModel> addFile(
    int songId, {
    WorshipUpload? file,
    String? name,
    String? url,
  }) async {
    final path = 'worship/songs/$songId/files';
    final json = file != null
        ? await _api.upload(
            path,
            fields: {'name': ?name},
            files: [('file', file.name, file.bytes)],
          )
        : await _api.post(path, body: {'name': name, 'url': url});
    return WorshipSongFileModel.fromJson(json);
  }

  Future<WorshipSongFileModel> renameFile(
    int fileId,
    String name, {
    String? url,
  }) async => WorshipSongFileModel.fromJson(
    await _api.patch(
      'worship/song-files/$fileId',
      body: {'name': name, 'url': ?url},
    ),
  );

  Future<void> deleteFile(int fileId) =>
      _api.delete('worship/song-files/$fileId');

  Future<WorshipSongImportResult> importSongs(
    List<WorshipUpload> files, {
    int? folderId,
  }) async {
    final json = await _api.upload(
      'worship/songs/import',
      fields: {if (folderId != null) 'folder_id': '$folderId'},
      files: [for (final f in files) ('files[]', f.name, f.bytes)],
    );
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    return WorshipSongImportResult(
      imported: worshipInt(meta['imported']) ?? 0,
      invalid: [
        if (meta['invalid'] is List)
          for (final n in meta['invalid'] as List) '$n',
      ],
      pdfSupported: meta['pdf_supported'] != false,
    );
  }

  Future<WorshipSongFolder> saveFolder(String name, {int? id}) async =>
      WorshipSongFolderModel.fromJson(
        id == null
            ? await _api.post('worship/song-folders', body: {'name': name})
            : await _api.put('worship/song-folders/$id', body: {'name': name}),
      );

  Future<void> deleteFolder(int id) => _api.delete('worship/song-folders/$id');

  /// Moves the chords to [key] for the whole team.
  Future<WorshipSongModel> changeKey(int songId, String key) async =>
      WorshipSongModel.fromJson(
        await _api.put('worship/songs/$songId/key', body: {'key': key}),
      );
}
