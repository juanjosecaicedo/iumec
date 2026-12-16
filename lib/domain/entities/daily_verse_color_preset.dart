/// A palette the administrators allow for a daily verse: background, an
/// optional gradient end and the text colour, as hex strings.
class DailyVerseColorPreset {
  final String name;
  final String background;
  final String? gradientEnd;
  final String text;

  const DailyVerseColorPreset({
    required this.name,
    required this.background,
    required this.text,
    this.gradientEnd,
  });

  bool get isGradient => gradientEnd != null && gradientEnd!.isNotEmpty;
}
