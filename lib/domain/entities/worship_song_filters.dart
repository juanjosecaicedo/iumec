/// The filters applied to the song list besides the search text.
class WorshipSongFilters {
  final String? key;
  final String? theme;
  final String? artist;
  final int? churchId;
  final String? churchName;
  final int? folderId;
  final String? folderName;
  final int? tempoMin;
  final int? tempoMax;

  const WorshipSongFilters({
    this.key,
    this.theme,
    this.artist,
    this.churchId,
    this.churchName,
    this.folderId,
    this.folderName,
    this.tempoMin,
    this.tempoMax,
  });

  static const none = WorshipSongFilters();

  /// The folder is not counted: it is shown as the list's title, not a chip.
  bool get isActive =>
      key != null ||
      theme != null ||
      artist != null ||
      churchId != null ||
      tempoMin != null ||
      tempoMax != null;

  bool get hasTempo => tempoMin != null || tempoMax != null;

  WorshipSongFilters _copy({
    Object? key = _keep,
    Object? theme = _keep,
    Object? artist = _keep,
    Object? church = _keep,
    Object? folder = _keep,
    Object? tempo = _keep,
  }) {
    final c = church is (int?, String?) ? church : (churchId, churchName);
    final f = folder is (int?, String?) ? folder : (folderId, folderName);
    final t = tempo is (int?, int?) ? tempo : (tempoMin, tempoMax);
    return WorshipSongFilters(
      key: identical(key, _keep) ? this.key : key as String?,
      theme: identical(theme, _keep) ? this.theme : theme as String?,
      artist: identical(artist, _keep) ? this.artist : artist as String?,
      churchId: c.$1,
      churchName: c.$2,
      folderId: f.$1,
      folderName: f.$2,
      tempoMin: t.$1,
      tempoMax: t.$2,
    );
  }

  WorshipSongFilters withKey(String? v) => _copy(key: v);
  WorshipSongFilters withTheme(String? v) => _copy(theme: v);
  WorshipSongFilters withArtist(String? v) => _copy(artist: v);
  WorshipSongFilters withChurch(int? id, String? name) =>
      _copy(church: (id, name));
  WorshipSongFilters withFolder(int? id, String? name) =>
      _copy(folder: (id, name));
  WorshipSongFilters withTempo(int? min, int? max) => _copy(tempo: (min, max));

  /// Clears every filter but the folder the list is showing.
  WorshipSongFilters cleared() =>
      WorshipSongFilters(folderId: folderId, folderName: folderName);

  /// Query-string parameters the API expects.
  Map<String, String> toQuery({required bool shared}) => {
    'key': ?key,
    'theme': ?theme,
    'artist': ?artist,
    if (shared && churchId != null) 'source_church_id': '$churchId',
    if (!shared && folderId != null) 'folder_id': '$folderId',
    if (tempoMin != null) 'tempo_min': '$tempoMin',
    if (tempoMax != null) 'tempo_max': '$tempoMax',
  };
}

const Object _keep = Object();
