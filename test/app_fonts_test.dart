import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/theme/app_fonts.dart';
import 'package:iumec/presentation/widgets/daily_verse/daily_verse_theme_helper.dart';
import 'package:material_ui/material_ui.dart';

const _all = [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700, FontWeight.w800];
const _verse = [FontWeight.w400, FontWeight.w600, FontWeight.w700];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Without the network, a typeface that is not in the app fails to load.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('the letters of the app come with it', () async {
    await GoogleFonts.pendingFonts([
      for (final weight in _all) GoogleFonts.inter(fontWeight: weight),
      for (final weight in _all.where((w) => w != FontWeight.w500)) GoogleFonts.plusJakartaSans(fontWeight: weight),
    ]);
  });

  for (final font in ['sans', 'serif', 'display', 'mono']) {
    test('and so do those of a verse: $font', () async {
      await GoogleFonts.pendingFonts([
        for (final weight in _verse)
          DailyVerseThemeHelper.resolveVerseTextStyle(fontKey: font, color: Colors.black, fontWeight: weight),
      ]);
    });
  }

  test('a typeface that is not in the app does fail here', () async {
    await expectLater(GoogleFonts.pendingFonts([GoogleFonts.lobster()]), throwsA(anything));
  });

  test('having them ready never stops the app from opening', () => expectLater(AppFonts.load(), completes));
}
