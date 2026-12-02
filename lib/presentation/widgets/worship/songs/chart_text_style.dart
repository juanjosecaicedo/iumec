import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/worship_song_chart.dart';

/// Fonts of a chart, from the member's size and weight preferences.
class ChartTextStyle {
  final TextStyle lyrics;
  final TextStyle chord;
  final TextStyle section;
  final TextStyle note;

  const ChartTextStyle(this.lyrics, this.chord, this.section, this.note);

  static FontWeight weight(String name) => switch (name) {
    'light' => FontWeight.w300,
    'medium' => FontWeight.w500,
    'bold' => FontWeight.w700,
    _ => FontWeight.w400,
  };

  /// The color the member picked for chords (green unless they chose another).
  static Color chordColor(BuildContext context, [String name = 'green']) =>
      LuminaFaithDesignSystem.chartColor(context, name);

  factory ChartTextStyle.of(BuildContext context, WorshipSongChart chart) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final size = chart.fontSize.toDouble();
    return ChartTextStyle(
      (theme.bodyLarge ?? const TextStyle()).copyWith(
        fontSize: size,
        height: 1.37,
        color: cs.onSurface,
        fontWeight: weight(chart.lyricsWeight),
      ),
      (theme.headlineSmall ?? const TextStyle()).copyWith(
        fontSize: (size * 0.85).roundToDouble(),
        height: 1.375,
        color: chordColor(context, chart.chordColor),
        fontWeight: weight(chart.chordsWeight),
      ),
      TextStyle(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.72,
        fontWeight: FontWeight.w600,
        color: cs.onSurfaceVariant,
      ),
      TextStyle(
        fontSize: 13,
        height: 18 / 13,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        color: LuminaFaithDesignSystem.chartColor(context, chart.notesColor),
      ),
    );
  }
}
