import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_sidebar_theme.dart';

class LuminaFaithDesignSystem {
  // Brand Colors (from DESIGN.md)
  static const Color primary = Color(0xFF2A6C00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(
    0xFF4DB806,
  ); // Vibrant Green for CTAs
  static const Color onPrimaryContainer = Color(0xFF164100);
  static const Color inversePrimary = Color(0xFF72DF39);

  static const Color secondary = Color(0xFF5F5E5E);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE4E2E1);
  static const Color onSecondaryContainer = Color(0xFF656464);

  static const Color tertiary = Color(0xFF5E5E5E);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFA2A1A1);
  static const Color onTertiaryContainer = Color(0xFF373838);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color warning = Color(0xFFF59E0B); // Orange color
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE0B2);
  static const Color onWarningContainer = Color(0xFFE65100);

  static const Color background = Color(0xFFF8F9FA);
  static const Color onBackground = Color(0xFF191C1D);

  static const Color surface = Color(0xFFF8F9FA);
  static const Color surfaceDim = Color(0xFFD9DADB);
  static const Color surfaceBright = Color(0xFFF8F9FA);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF3F4F5);
  static const Color surfaceContainer = Color(0xFFEDEEEF);
  static const Color surfaceContainerHigh = Color(0xFFE7E8E9);
  static const Color surfaceContainerHighest = Color(0xFFE1E3E4);
  static const Color onSurface = Color(0xFF191C1D);
  static const Color onSurfaceVariant = Color(0xFF3F4A37);
  static const Color surfaceVariant = Color(0xFFE1E3E4);

  static const Color outline = Color(0xFF6F7B65);
  static const Color outlineVariant = Color(0xFFBECBB2);
  static const Color inverseSurface = Color(0xFF2E3132);
  static const Color inverseOnSurface = Color(0xFFF0F1F2);

  // Custom Gray Borders
  static const Color cardBorderColor = Color(0xFFE0E0E0);

  // Spacing (8px stepping system)
  static const double spaceBase = 4.0;
  static const double spaceXs = 8.0;
  static const double spaceSm = 16.0;
  static const double spaceMd = 24.0;
  static const double spaceLg = 40.0;
  static const double spaceXl = 64.0;
  static const double spaceGutter = 24.0;
  static const double marginMobile = 16.0;
  static const double marginDesktop = 80.0;

  // Shapes & Border Radii
  static const double radiusSm = 4.0; // sm: 0.25rem
  static const double radiusDefault =
      8.0; // DEFAULT: 0.5rem (Standard UI Buttons/Inputs)
  static const double radiusMd = 12.0; // md: 0.75rem
  static const double radiusLg = 16.0; // lg: 1.0rem (Cards/Image Containers)
  static const double radiusXl = 24.0; // xl: 1.5rem
  static const double radiusFull = 9999.0; // full: 9999px (Pills/Badges)

  // Typography definitions (Plus Jakarta Sans for headings, Inter for body)
  static TextStyle get headlineXl => GoogleFonts.plusJakartaSans(
    fontSize: 48.0,
    fontWeight: FontWeight.w700,
    height: 56.0 / 48.0,
    letterSpacing: -0.02 * 48.0,
    color: onBackground,
  );

  static TextStyle get headlineLg => GoogleFonts.plusJakartaSans(
    fontSize: 32.0,
    fontWeight: FontWeight.w700,
    height: 40.0 / 32.0,
    color: onBackground,
  );

  static TextStyle get headlineLgMobile => GoogleFonts.plusJakartaSans(
    fontSize: 28.0,
    fontWeight: FontWeight.w700,
    height: 36.0 / 28.0,
    color: onBackground,
  );

  static TextStyle get headlineMd => GoogleFonts.plusJakartaSans(
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
    height: 32.0 / 24.0,
    color: onBackground,
  );

  static TextStyle get headlineSm => GoogleFonts.plusJakartaSans(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 28.0 / 20.0,
    color: onBackground,
  );

  static TextStyle get bodyLg => GoogleFonts.inter(
    fontSize: 18.0,
    fontWeight: FontWeight.w400,
    height: 28.0 / 18.0,
    color: onSurfaceVariant,
  );

  static TextStyle get bodyMd => GoogleFonts.inter(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    color: onSurfaceVariant,
  );

  static TextStyle get bodySm => GoogleFonts.inter(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    color: onSurfaceVariant,
  );

  static TextStyle get labelMd => GoogleFonts.inter(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    height: 16.0 / 14.0,
    letterSpacing: 0.05 * 14.0,
    color: onBackground,
  );

  /// Returns [lightColor] in light mode and a lightened, WCAG-AA-readable
  /// variant in dark mode.
  static Color adaptiveAccent(BuildContext context, Color lightColor) {
    if (Theme.of(context).brightness == Brightness.light) return lightColor;
    return Color.lerp(lightColor, Colors.white, 0.38)!;
  }

  /// Returns [lightBg] (or a soft tint) in light mode and a low-opacity tint
  /// in dark mode so badges and icon containers blend into dark surfaces.
  static Color adaptiveTintedBg(
    BuildContext context,
    Color baseColor, {
    Color? lightBg,
  }) {
    if (Theme.of(context).brightness == Brightness.light) {
      return lightBg ?? baseColor.withValues(alpha: 0.12);
    }
    return baseColor.withValues(alpha: 0.18);
  }

  // Helper to determine if we are on a desktop layout (width > 800)
  static double getPageMargin(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 800) {
      return marginDesktop;
    } else if (width > 600) {
      return spaceLg; // Tablet margin
    } else if (width < 340) {
      return 10.0; // Extra narrow mobile
    } else {
      return marginMobile;
    }
  }

  // Shared field decoration (rounded, filled) used across every form in the app
  static InputDecoration fieldDecoration({
    String? label,
    String? hint,
    IconData? icon,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Widget? prefix,
    String? errorText,
    bool alignLabelWithHint = false,
    FloatingLabelBehavior? floatingLabelBehavior,
    BuildContext? context,
  }) {
    final cs = context != null ? Theme.of(context).colorScheme : null;
    final resolvedPrefixIcon =
        prefixIcon ??
        (icon != null
            ? (cs != null ? Icon(icon, color: cs.onSurfaceVariant) : Icon(icon))
            : null);
    OutlineInputBorder border({
      Color color = Colors.transparent,
      double width = 1.0,
    }) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      borderSide: color == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: resolvedPrefixIcon,
      suffixIcon: suffixIcon,
      prefix: prefix,
      errorText: errorText,
      alignLabelWithHint: alignLabelWithHint,
      floatingLabelBehavior: floatingLabelBehavior,
      filled: true,
      fillColor: cs?.surfaceContainerLow,
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(color: primaryContainer, width: 2.0),
      errorBorder: border(color: error),
      focusedErrorBorder: border(color: error, width: 2.0),
    );
  }

  // Helper for internal card padding
  static double getCardPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 340) {
      return 12.0; // Extra narrow mobile
    } else if (width < 600) {
      return 16.0; // Standard mobile
    } else {
      return spaceMd; // Tablet/Desktop (24.0)
    }
  }

  // ThemeData constructor
  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: cardBorderColor,
        inverseSurface: inverseSurface,
        onInverseSurface: inverseOnSurface,
        surfaceTint: primary,
      ),
      scaffoldBackgroundColor: background,

      // Text Theme
      textTheme: TextTheme(
        headlineLarge: headlineLg,
        headlineMedium: headlineMd,
        headlineSmall: headlineSm,
        bodyLarge: bodyLg,
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelMedium: labelMd,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: cardBorderColor, width: 1.0),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        prefixIconColor: secondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 12.0,
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: cardBorderColor, width: 1.0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: cardBorderColor, width: 1.0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(
            color: primaryContainer,
            width: 2.0,
          ), // Turns Primary Green on focus
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        labelStyle: GoogleFonts.inter(fontSize: 14.0, color: onSurfaceVariant),
        hintStyle: GoogleFonts.inter(fontSize: 14.0, color: secondary),
      ),

      // ElevatedButton Theme (Primary Button)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryContainer, // Solid Green (#4DB806)
          foregroundColor: onPrimary, // White text
          minimumSize: const Size(0, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault), // 8px radius
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // OutlinedButton Theme (Secondary Button)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent, // transparent background
          foregroundColor: primaryContainer, // Green text
          minimumSize: const Size(0, 48.0),
          side: const BorderSide(
            color: primaryContainer,
            width: 2.0,
          ), // 2px Green border
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault), // 8px radius
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: primaryContainer.withValues(alpha: 0.10),
        disabledColor: surfaceContainer,
        selectedColor: primaryContainer.withValues(alpha: 0.20),
        secondarySelectedColor: primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        shape: const StadiumBorder(), // full pill
        labelStyle: GoogleFonts.inter(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: primary, // Green text
        ),
        brightness: Brightness.light,
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryContainer,
        linearTrackColor: surfaceContainer,
      ),
      extensions: const [AppSidebarTheme.light],
    );
  }

  static ThemeData get darkThemeData {
    const darkBg = Color(0xFF111315);
    const darkSurface = Color(0xFF1A1D1F);
    const darkSurfaceHigh = Color(0xFF23272A);
    const darkOnSurface = Color(0xFFECEEEF);
    const darkOnSurfaceVariant = Color(0xFFA7B0A4);
    const darkBorder = Color(0xFF2D3236);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: inversePrimary,
        onPrimary: Color(0xFF0E2900),
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimary,
        secondary: Color(0xFF9EA0A1),
        onSecondary: Color(0xFF1C1E20),
        secondaryContainer: darkSurfaceHigh,
        onSecondaryContainer: darkOnSurface,
        tertiary: Color(0xFF9EA0A1),
        onTertiary: Color(0xFF1C1E20),
        tertiaryContainer: darkSurfaceHigh,
        onTertiaryContainer: darkOnSurface,
        error: Color(0xFFFFB4AB),
        onError: Color(0xFF690005),
        errorContainer: Color(0xFF93000A),
        onErrorContainer: Color(0xFFFFDAD6),
        surface: darkSurface,
        onSurface: darkOnSurface,
        surfaceContainerLowest: darkSurface,
        surfaceContainerLow: const Color(0xFF202427),
        surfaceContainer: const Color(0xFF25292D),
        surfaceContainerHigh: darkSurfaceHigh,
        surfaceContainerHighest: const Color(0xFF2C3136),
        onSurfaceVariant: darkOnSurfaceVariant,
        outline: const Color(0xFF5A6356),
        outlineVariant: darkBorder,
        inverseSurface: Color(0xFFE1E3E4),
        onInverseSurface: Color(0xFF191C1D),
        surfaceTint: inversePrimary,
      ),
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: darkOnSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLg.copyWith(color: darkOnSurface),
        headlineMedium: headlineMd.copyWith(color: darkOnSurface),
        headlineSmall: headlineSm.copyWith(color: darkOnSurface),
        bodyLarge: bodyLg.copyWith(color: darkOnSurface),
        bodyMedium: bodyMd.copyWith(color: darkOnSurfaceVariant),
        bodySmall: bodySm.copyWith(color: darkOnSurfaceVariant),
        labelMedium: labelMd.copyWith(color: darkOnSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: darkBorder, width: 1.0),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF202427),
        prefixIconColor: darkOnSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 12.0,
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: darkBorder, width: 1.0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: darkBorder, width: 1.0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: primaryContainer, width: 2.0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusDefault),
            topRight: Radius.circular(radiusDefault),
          ),
        ),
        labelStyle: GoogleFonts.inter(fontSize: 14.0, color: darkOnSurfaceVariant),
        hintStyle: GoogleFonts.inter(fontSize: 14.0, color: darkOnSurfaceVariant),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(color: darkBorder),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryContainer,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: inversePrimary,
          minimumSize: const Size(0, 48.0),
          side: const BorderSide(color: inversePrimary, width: 2.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: inversePrimary.withValues(alpha: 0.14),
        disabledColor: darkSurfaceHigh,
        selectedColor: inversePrimary.withValues(alpha: 0.24),
        secondarySelectedColor: primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.inter(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: inversePrimary,
        ),
        brightness: Brightness.dark,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryContainer,
        linearTrackColor: darkSurfaceHigh,
      ),
      extensions: const [AppSidebarTheme.dark],
    );
  }
}
