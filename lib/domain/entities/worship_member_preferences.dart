/// How the member reads every song.
class WorshipMemberPreferences {
  final String songView;
  final String chordNotation;
  final int fontSize;
  final String lyricsWeight;
  final String chordsWeight;
  final bool compactView;
  final bool twoColumns;
  final String chordColor;
  final String notesColor;
  final bool showDetails;

  const WorshipMemberPreferences({
    required this.songView,
    required this.chordNotation,
    required this.fontSize,
    required this.lyricsWeight,
    required this.chordsWeight,
    required this.compactView,
    required this.twoColumns,
    this.chordColor = 'green',
    this.notesColor = 'amber',
    this.showDetails = true,
  });
}
