/// A section of the chart in the order it appears in [WorshipSongChart.content]:
/// how many times it repeats and the team's note for it.
class WorshipChartSection {
  final String name;
  final int repeat;
  final String? note;

  const WorshipChartSection({required this.name, this.repeat = 1, this.note});
}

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
  final String chordColor; // palette name, see LuminaFaithDesignSystem.chartColor
  final String notesColor;
  final bool showDetails;
  final String? description;
  final List<WorshipChartSection> sections;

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
    this.chordColor = 'green',
    this.notesColor = 'amber',
    this.showDetails = true,
    this.description,
    this.sections = const [],
  });

  /// The section at [index] among the headers of [content], else by its name.
  WorshipChartSection? sectionAt(int index, String name) {
    if (index < sections.length &&
        sections[index].name.toLowerCase() == name.toLowerCase()) {
      return sections[index];
    }
    for (final s in sections) {
      if (s.name.toLowerCase() == name.toLowerCase()) return s;
    }
    return null;
  }
}
