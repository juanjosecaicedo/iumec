import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/daily_verse_formatters.dart';

/// Reaction emoji rendered with a color emoji font.
///
/// "❤️" (U+2764 + VS16) also exists as a plain text glyph in regular fonts,
/// so without an explicit emoji font some platforms (Flutter web) draw it as
/// a black/monochrome heart instead of the red emoji from the design.
class ReactionEmoji extends StatelessWidget {
  final String type;
  final double size;

  const ReactionEmoji({super.key, required this.type, this.size = 22});

  static TextStyle _style(double size) {
    try {
      return GoogleFonts.getFont('Noto Color Emoji', fontSize: size, height: 1.1);
    } catch (_) {
      return TextStyle(fontSize: size, height: 1.1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      dailyVerseReactionEmoji[type] ?? '',
      textScaler: TextScaler.noScaling,
      style: _style(size).copyWith(
        fontFamilyFallback: const ['Noto Color Emoji', 'Apple Color Emoji', 'Segoe UI Emoji'],
      ),
    );
  }
}
