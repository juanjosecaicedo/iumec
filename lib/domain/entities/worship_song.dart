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
  });

  bool get isShared => visibility == 'shared';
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

  const WorshipSongDraft({
    required this.title,
    required this.defaultKey,
    this.artist,
    this.tempo,
    this.timeSignature,
    this.themes = const [],
    this.content,
    this.shared = false,
  });
}
