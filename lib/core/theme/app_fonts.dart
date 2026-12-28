import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The app's typefaces, shipped in `assets/fonts/`. `google_fonts` finds them
/// there by file name instead of downloading them, so each weight in use needs
/// its file.
abstract final class AppFonts {
  /// Longest the first screen waits for them: better the system's letters than
  /// a blank screen.
  static const _patience = Duration(seconds: 3);

  static const _families = ['Inter', 'PlusJakartaSans', 'PlayfairDisplay', 'Merriweather', 'JetBrainsMono'];

  /// What the first screen shows: the app's letters, and those a member can
  /// choose for their verse.
  static List<TextStyle> get _first => [
    for (final weight in const [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700])
      GoogleFonts.inter(fontWeight: weight),
    GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
    GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
    GoogleFonts.playfairDisplay(fontWeight: FontWeight.w600),
    GoogleFonts.merriweather(fontWeight: FontWeight.w600),
    GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w600),
  ];

  /// Has them ready before the first screen, or the texts would show in one
  /// typeface and then change to another.
  static Future<void> load() async {
    LicenseRegistry.addLicense(_licenses);
    try {
      await GoogleFonts.pendingFonts(_first).timeout(_patience);
    } catch (e) {
      debugPrint('[Fonts] the first screen goes on without them: $e');
    }
  }

  static Stream<LicenseEntry> _licenses() async* {
    for (final family in _families) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString('assets/fonts/$family-OFL.txt'));
    }
  }
}
