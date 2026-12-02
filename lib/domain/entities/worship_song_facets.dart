/// A church that shares songs (shared library filter).
class WorshipSourceChurch {
  final int id;
  final String name;

  const WorshipSourceChurch({required this.id, required this.name});
}

/// The values the song list can be filtered by, for one library.
class WorshipSongFacets {
  final List<String> keys;
  final List<String> themes;
  final List<String> artists;
  final List<WorshipSourceChurch> churches;
  final int? tempoMin;
  final int? tempoMax;

  const WorshipSongFacets({
    this.keys = const [],
    this.themes = const [],
    this.artists = const [],
    this.churches = const [],
    this.tempoMin,
    this.tempoMax,
  });

  /// A tempo range can be chosen only when the songs differ in tempo.
  bool get hasTempoRange =>
      tempoMin != null && tempoMax != null && tempoMin! < tempoMax!;
}
