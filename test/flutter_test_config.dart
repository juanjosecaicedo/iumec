import 'dart:async';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Runs before each test file. The app opens with its typefaces ready, and so
/// do the tests: one loading halfway would repaint the texts under them.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  const weights = [FontWeight.w400, FontWeight.w600, FontWeight.w700];
  await GoogleFonts.pendingFonts([
    for (final weight in [...weights, FontWeight.w500, FontWeight.w800]) GoogleFonts.inter(fontWeight: weight),
    for (final weight in [...weights, FontWeight.w800]) GoogleFonts.plusJakartaSans(fontWeight: weight),
    for (final weight in weights) ...[
      GoogleFonts.playfairDisplay(fontWeight: weight),
      GoogleFonts.merriweather(fontWeight: weight),
      GoogleFonts.jetBrainsMono(fontWeight: weight),
    ],
  ]);
  await testMain();
}
