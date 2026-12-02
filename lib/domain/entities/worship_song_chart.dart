/// A song as one member reads it: the server already transposed it, applied the
/// capo, converted the notation and filtered the view. [content] is ChordPro.
class WorshipSongChart {
  final int songId;
  final String title;
  final String? artist;
  final String defaultKey;
  final String soundingKey;
  final String shapeKey;
  final int capo;
  final String view; // both | chords | lyrics
  final String notation; // american | numbers | numerals
  final bool compactView;
  final bool twoColumns;
  final int fontSize;
  final String lyricsWeight;
  final String chordsWeight;
  final int? autoscrollSpeed;
  final String? note;
  final String content;

  const WorshipSongChart({
    required this.songId,
    required this.title,
    required this.defaultKey,
    required this.soundingKey,
    required this.shapeKey,
    required this.capo,
    required this.view,
    required this.notation,
    required this.compactView,
    required this.twoColumns,
    required this.fontSize,
    required this.lyricsWeight,
    required this.chordsWeight,
    required this.content,
    this.artist,
    this.autoscrollSpeed,
    this.note,
  });
}
