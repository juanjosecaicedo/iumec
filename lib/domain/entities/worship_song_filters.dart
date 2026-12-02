/// The filters applied to the song list besides the search text.
class WorshipSongFilters {
  final String? key;
  final String? theme;
  final int? churchId;
  final String? churchName;
  final int? tempoMin;
  final int? tempoMax;

  const WorshipSongFilters({
    this.key,
    this.theme,
    this.churchId,
    this.churchName,
    this.tempoMin,
    this.tempoMax,
  });

  static const none = WorshipSongFilters();

  bool get isActive =>
      key != null ||
      theme != null ||
      churchId != null ||
      tempoMin != null ||
      tempoMax != null;

  bool get hasTempo => tempoMin != null || tempoMax != null;

  WorshipSongFilters withKey(String? v) => WorshipSongFilters(
    key: v,
    theme: theme,
    churchId: churchId,
    churchName: churchName,
    tempoMin: tempoMin,
    tempoMax: tempoMax,
  );

  WorshipSongFilters withTheme(String? v) => WorshipSongFilters(
    key: key,
    theme: v,
    churchId: churchId,
    churchName: churchName,
    tempoMin: tempoMin,
    tempoMax: tempoMax,
  );

  WorshipSongFilters withChurch(int? id, String? name) => WorshipSongFilters(
    key: key,
    theme: theme,
    churchId: id,
    churchName: name,
    tempoMin: tempoMin,
    tempoMax: tempoMax,
  );

  WorshipSongFilters withTempo(int? min, int? max) => WorshipSongFilters(
    key: key,
    theme: theme,
    churchId: churchId,
    churchName: churchName,
    tempoMin: min,
    tempoMax: max,
  );

  /// Query-string parameters the API expects.
  Map<String, String> toQuery({required bool shared}) => {
    'key': ?key,
    'theme': ?theme,
    if (shared && churchId != null) 'source_church_id': '$churchId',
    if (tempoMin != null) 'tempo_min': '$tempoMin',
    if (tempoMax != null) 'tempo_max': '$tempoMax',
  };
}
