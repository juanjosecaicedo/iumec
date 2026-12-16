import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../domain/entities/daily_verse.dart';

class DailyVerseThemeHelper {
  static Color parseHexColor(
    String? hex, {
    Color fallback = const Color(0xFF1E3A8A),
  }) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    var clean = hex.trim().replaceAll('#', '');
    if (clean.length == 3) {
      clean = clean.split('').map((c) => '$c$c').join();
    }
    if (clean.length == 6) {
      clean = 'FF$clean';
    }
    if (clean.length != 8) return fallback;
    final parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return fallback;
    return Color(parsed);
  }

  static BoxDecoration buildBackgroundDecoration(
    DailyVerse verse, {
    BorderRadius? borderRadius,
  }) {
    final startColor = parseHexColor(
      verse.themeBackgroundColor,
      fallback: const Color(0xFF1E3A8A),
    );

    if (verse.isGradient) {
      final endColor = parseHexColor(
        verse.themeBackgroundGradientEnd,
        fallback: const Color(0xFF3B82F6),
      );
      return BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
      );
    }

    return BoxDecoration(borderRadius: borderRadius, color: startColor);
  }

  /// The same background from loose theme values, for the form's preview.
  static BoxDecoration themeDecoration({
    required bool gradient,
    required String background,
    String? gradientEnd,
    BorderRadius? borderRadius,
  }) {
    final start = parseHexColor(background);
    if (!gradient || gradientEnd == null) return BoxDecoration(borderRadius: borderRadius, color: start);
    return BoxDecoration(
      borderRadius: borderRadius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [start, parseHexColor(gradientEnd, fallback: const Color(0xFF3B82F6))],
      ),
    );
  }

  static TextAlign resolveTextAlign(String alignment) {
    switch (alignment) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      default:
        return TextAlign.center;
    }
  }

  static CrossAxisAlignment resolveCrossAxisAlignment(String alignment) {
    switch (alignment) {
      case 'left':
        return CrossAxisAlignment.start;
      case 'right':
        return CrossAxisAlignment.end;
      default:
        return CrossAxisAlignment.center;
    }
  }

  static TextStyle resolveVerseTextStyle({
    required String fontKey,
    required Color color,
    double fontSize = 17.0,
    FontWeight fontWeight = FontWeight.w600,
    double height = 1.45,
  }) {
    final base = TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
    );

    if (!GoogleFonts.config.allowRuntimeFetching) {
      return base.copyWith(
        fontFamily: switch (fontKey) {
          'serif' || 'display' => 'serif',
          'mono' => 'monospace',
          _ => null,
        },
      );
    }

    switch (fontKey) {
      case 'serif':
        return GoogleFonts.merriweather(textStyle: base);
      case 'display':
        return GoogleFonts.playfairDisplay(textStyle: base);
      case 'mono':
        return GoogleFonts.jetBrainsMono(textStyle: base);
      default:
        return GoogleFonts.plusJakartaSans(textStyle: base);
    }
  }
}
