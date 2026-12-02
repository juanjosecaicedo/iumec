/// One part of the order a song is played in: a section name and how many
/// times it repeats in a row ("Coro ×2").
class WorshipSongPart {
  final String name;
  final int repeat;

  const WorshipSongPart({required this.name, this.repeat = 1});

  WorshipSongPart withRepeat(int value) =>
      WorshipSongPart(name: name, repeat: value.clamp(1, 10));

  Map<String, dynamic> toJson() => {'name': name, 'repeat': repeat};
}

/// A song of the worship library (own or shared by another church).
class WorshipSong {
  final int id;
  final int churchId;
  final String? churchName;
  final String visibility;
  final String title;
  final String? artist;
  final String defaultKey;
  final int? tempo;
  final String? timeSignature;
  final List<String> themes;
  final String? content;
  final String? originalKey;
  final String? description;
  final List<WorshipSongPart> structure;
  final Map<String, String> sectionNotes;
  final List<int> folderIds;
  final int filesCount;
  final bool isFavorite;

  /// The lyric line that matched a search, without chords.
  final String? lyricMatch;

  const WorshipSong({
    required this.id,
    required this.churchId,
    required this.visibility,
    required this.title,
    required this.defaultKey,
    this.churchName,
    this.artist,
    this.tempo,
    this.timeSignature,
    this.themes = const [],
    this.content,
    this.originalKey,
    this.description,
    this.structure = const [],
    this.sectionNotes = const {},
    this.folderIds = const [],
    this.filesCount = 0,
    this.isFavorite = false,
    this.lyricMatch,
  });

  bool get isShared => visibility == 'shared';
  bool get hasFiles => filesCount > 0;

  /// The same song, saved or not by the member (for optimistic updates).
  WorshipSong withFavorite(bool value) => WorshipSong(
    id: id,
    churchId: churchId,
    visibility: visibility,
    title: title,
    defaultKey: defaultKey,
    churchName: churchName,
    artist: artist,
    tempo: tempo,
    timeSignature: timeSignature,
    themes: themes,
    content: content,
    originalKey: originalKey,
    description: description,
    structure: structure,
    sectionNotes: sectionNotes,
    folderIds: folderIds,
    filesCount: filesCount,
    isFavorite: value,
    lyricMatch: lyricMatch,
  );
}

class WorshipSongPage {
  final List<WorshipSong> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const WorshipSongPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

/// Fields the form sends to create or update a song.
class WorshipSongDraft {
  final String title;
  final String? artist;
  final String defaultKey;
  final int? tempo;
  final String? timeSignature;
  final List<String> themes;
  final String? content;
  final bool shared;
  final String? description;
  final List<WorshipSongPart> structure;
  final Map<String, String> sectionNotes;

  /// Folders of the church; null leaves the song's folders as they are.
  final List<int>? folderIds;

  const WorshipSongDraft({
    required this.title,
    required this.defaultKey,
    this.artist,
    this.tempo,
    this.timeSignature,
    this.themes = const [],
    this.content,
    this.shared = false,
    this.description,
    this.structure = const [],
    this.sectionNotes = const {},
    this.folderIds,
  });
}
