import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/badge_paths.dart';

/// The color and the drawing of each badge, by its key in the API.
class BadgeLook {
  final Color color;
  final BadgeGlyph glyph;

  const BadgeLook(this.color, this.glyph);

  /// Not const: the tones come from the list of the word search.
  static final Map<String, BadgeLook> _looks = {
    'streak': const BadgeLook(GamePalette.streakDay, BadgeGlyph.flame),
    'correct': BadgeLook(_tone(5), BadgeGlyph.bulb),
    'perfect': BadgeLook(_tone(1), BadgeGlyph.star),
    'books': BadgeLook(_tone(3), BadgeGlyph.compass),
    'early': const BadgeLook(GamePalette.pink, BadgeGlyph.sunrise),
    'missions': BadgeLook(_tone(4), BadgeGlyph.flag),
    'league': BadgeLook(_tone(2), BadgeGlyph.rise),
    'champion': const BadgeLook(GamePalette.purple, BadgeGlyph.crown),
    'cell': const BadgeLook(GamePalette.podiumBlueSide, BadgeGlyph.group),
    'memorizer': const BadgeLook(GamePalette.slate, BadgeGlyph.book),
    'friends': const BadgeLook(GamePalette.rust, BadgeGlyph.cup),
  };

  static Color _tone(int index) => LuminaFaithDesignSystem.wordTone(index);

  /// A badge the app does not know yet gets the star.
  static BadgeLook of(String? key) => _looks[key] ?? _looks['perfect']!;

  static const _roman = ['I', 'II', 'III', 'IV', 'V'];

  /// The level in Roman numerals, from I to V.
  static String roman(int? level) => _roman[((level ?? 1) - 1).clamp(0, 4)];
}
