import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Text style for reaction emojis. "❤️" also has a plain text glyph in the
/// regular fonts, so without an emoji font first it shows as a black heart
/// (same fix as the daily verse reactions).
TextStyle chatEmojiStyle(double size) {
  TextStyle base;
  try {
    base = GoogleFonts.getFont('Noto Color Emoji', fontSize: size, height: 1.1);
  } catch (_) {
    base = TextStyle(fontSize: size, height: 1.1);
  }
  return base.copyWith(
    fontFamilyFallback: const ['Noto Color Emoji', 'Apple Color Emoji', 'Segoe UI Emoji'],
  );
}
