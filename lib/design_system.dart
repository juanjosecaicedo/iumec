import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_sidebar_theme.dart';


/// Colors of the word search map landscape ([LuminaFaithDesignSystem.mapScene]).
typedef MapSceneColors = ({
  Color sky,
  Color hill,
  Color hillDeep,
  Color tree,
  Color trunk,
  Color cloud,
  Color band,
  Color walked,
  Color ahead,
});

/// Colors of a word search being played ([LuminaFaithDesignSystem.wordSky]).
typedef WordSkyColors = ({
  Color sky,
  Color hill,
  Color hillDeep,
  Color cloud,
  Color card,
  Color muted,
  Color dot,
});

/// Colors of a daily challenge question ([LuminaFaithDesignSystem.dawn]).
typedef DawnColors = ({
  Color sky,
  Color sun,
  Color ray,
  Color ink,
  Color muted,
  Color track,
  Color action,
  Color onAction,
  Color actionFill,
});

class LuminaFaithDesignSystem {
  // Brand Colors (from DESIGN.md)
  static const Color primary = Color(0xFF2A6C00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(
    0xFF4DB806,
  ); // Vibrant Green for CTAs
  static const Color onPrimaryContainer = Color(0xFF2A6C00);
  static const Color inversePrimary = Color(0xFF72DF39);

  static const Color secondary = Color(0xFF404040);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFF5F5F5);
  static const Color onSecondaryContainer = Color(0xFF0A0A0A);

  static const Color tertiary = Color(0xFF737373);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFF5F5F5);
  static const Color onTertiaryContainer = Color(0xFF0A0A0A);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color warning = Color(0xFFF59E0B); // Orange color
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE0B2);
  static const Color onWarningContainer = Color(0xFFE65100);

  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF0A0A0A);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFDBDBDB);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFAFAFA);
  static const Color surfaceContainer = Color(0xFFF5F5F5);
  static const Color surfaceContainerHigh = Color(0xFFEFEFEF);
  static const Color surfaceContainerHighest = Color(0xFFEBEBEB);
  static const Color onSurface = Color(0xFF0A0A0A);
  static const Color onSurfaceVariant = Color(0xFF737373);
  static const Color surfaceVariant = Color(0xFFEBEBEB);

  static const Color outline = Color(0xFFDBDBDB);
  static const Color outlineVariant = Color(0xFFEFEFEF);
  static const Color inverseSurface = Color(0xFF262626);
  static const Color inverseOnSurface = Color(0xFFF0F1F2);

  // Monochrome redesign tokens: white/black UI, green only for active states.
  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF737373);
  static const Color surfaceMuted = Color(0xFFF5F5F5);
  static const Color border = Color(0xFFEFEFEF);
  static const Color divider = Color(0xFFDBDBDB);
  static const Color activeFill = Color(0xFFEAF6E1); // #4DB806 at 12%
  static const Color errorFill = Color(0xFFFFDAD6);

  // Dark-mode counterparts
  static const Color darkActive = Color(0xFF72DF39);
  static const Color darkActiveFill = Color(0xFF122409); // #72DF39 at 16%

  // Custom Gray Borders
  static const Color cardBorderColor = Color(0xFFEFEFEF);

  // Chart palette: colors a member can pick for chords and section notes.
  // Light-mode values; chartColor() adapts them to dark mode.
  static const Color chartBlue = Color(0xFF1D4ED8);
  static const Color chartPurple = Color(0xFF7C3AED);
  static const Color chartAmber = Color(0xFFB45309);

  // Covers members pick for their friend challenges (user-chosen, like verse
  // themes): a solid tint behind a white icon, in light and dark mode.
  static const Map<String, Color> friendCovers = {
    'flame': Color(0xFF1F4D2B),
    'star': Color(0xFF1D3F73),
    'bible': Color(0xFF7A3B0C),
    'crown': Color(0xFF4B2A7A),
    'mountain': Color(0xFF0F5560),
    'leaf': Color(0xFF3D3D3D),
  };

  static Color friendCover(String cover) => friendCovers[cover] ?? friendCovers['star']!;

  // League emblems, one per division (1 Semilla … 6 Corona): stroke and fill.
  // Like the statistics charts, they keep their own palette (see DESIGN.md).
  static const List<({Color ink, Color soft})> leagueTones = [
    (ink: Color(0xFF8A5A2B), soft: Color(0xFFF6EFE6)),
    (ink: Color(0xFF3F8F1F), soft: Color(0xFFEEF7E8)),
    (ink: Color(0xFFA8740C), soft: Color(0xFFFBF4E2)),
    (ink: Color(0xFF5F7A1E), soft: Color(0xFFF1F4E4)),
    (ink: Color(0xFF1F5C3A), soft: Color(0xFFE6F1EA)),
    (ink: Color(0xFF6D3FC4), soft: Color(0xFFF4EFFD)),
  ];
  static const Color leagueGold = Color(0xFFC99A1A);

  /// The tone of division [level] (1–6, clamped).
  static ({Color ink, Color soft}) leagueTone(int level) => leagueTones[(level - 1).clamp(0, leagueTones.length - 1)];

  // Trophy of the first place in the daily challenge ranking.
  static const Color trophyGold = Color(0xFFF2B705);
  static const Color trophyGoldInk = Color(0xFFA87800);

  /// Stars won in the word search (icons and the ★ in texts). The three stars
  /// revealed when a level is finished keep the active color.
  static const Color starYellow = Color(0xFFF2B705);

  /// Podium medals of the rankings: ring, background, text and the lighter
  /// inner leaves of the laurel.
  static const Color medalGold = Color(0xFFE0B23A);
  static const Color medalGoldSoft = Color(0xFFFDF3D0);
  static const Color medalGoldInk = Color(0xFF7A5500);
  static const Color medalGoldLeaf = Color(0xFFF0CF74);
  static const Color medalSilver = Color(0xFFA8B0BB);
  static const Color medalSilverSoft = Color(0xFFEEF0F3);
  static const Color medalSilverInk = Color(0xFF4B5563);
  static const Color medalSilverLeaf = Color(0xFFCBD1D9);
  static const Color medalBronze = Color(0xFFC98A5A);
  static const Color medalBronzeSoft = Color(0xFFF8E6D8);
  static const Color medalBronzeInk = Color(0xFF8A4B1F);
  static const Color medalBronzeLeaf = Color(0xFFE2B591);

  /// The palette names the API stores for chords and notes.
  static const List<String> chartPalette = [
    'green',
    'blue',
    'ink',
    'amber',
    'purple',
    'gray',
  ];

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
    color: textPrimary,
  );

  static TextStyle get bodyMd => GoogleFonts.inter(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    color: textPrimary,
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

  /// Inter at an exact size and weight. Use it when a text leaves the sizes of
  /// the theme: a bare `TextStyle(fontWeight: …)` keeps the regular font file,
  /// so bold comes out faked, and inherits Material's letter spacing.
  static TextStyle interText(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    Color? color,
  }) => GoogleFonts.inter(fontSize: size, fontWeight: weight, height: height, letterSpacing: 0, color: color);

  /// Plus Jakarta Sans in bold, for titles at an exact size.
  static TextStyle titleText(double size, {double height = 1.3, Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: height,
    letterSpacing: 0,
    color: color,
  );

  /// Returns [lightColor] in light mode and a readable counterpart in dark
  /// mode (ink tokens flip to light ink; other colors are lightened).
  static Color adaptiveAccent(BuildContext context, Color lightColor) {
    if (Theme.of(context).brightness == Brightness.light) return lightColor;
    if (lightColor == textSecondary) return const Color(0xFFA8A8A8);
    if (lightColor.computeLuminance() < 0.1) return const Color(0xFFF5F5F5);
    return Color.lerp(lightColor, Colors.white, 0.38)!;
  }

  /// The color of a chart palette name ('green', 'blue', 'ink', 'amber',
  /// 'purple', 'gray'), readable in light and dark mode.
  static Color chartColor(BuildContext context, String name) {
    final cs = Theme.of(context).colorScheme;
    return switch (name) {
      'ink' => cs.onSurface,
      'gray' => cs.onSurfaceVariant,
      'blue' => adaptiveAccent(context, chartBlue),
      'purple' => adaptiveAccent(context, chartPurple),
      'amber' => adaptiveAccent(context, chartAmber),
      _ => cs.primary,
    };
  }

  /// Colors of the first four places in the daily challenge ranking: green,
  /// blue, amber and purple. `ink` fills the rank badge, `line` borders the
  /// row and `soft` is its background. Null from the fifth place on.
  static ({Color ink, Color line, Color soft})? rankTone(
    BuildContext context,
    int rank,
  ) {
    final base = switch (rank) {
      1 => Theme.of(context).colorScheme.primary,
      2 => adaptiveAccent(context, chartBlue),
      3 => adaptiveAccent(context, chartAmber),
      4 => adaptiveAccent(context, chartPurple),
      _ => null,
    };
    if (base == null) return null;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return (
      ink: base,
      line: base.withValues(alpha: dark ? 0.6 : 0.5),
      soft: base.withValues(alpha: dark ? 0.16 : 0.07),
    );
  }

  // The games in play (see "Games in play" in DESIGN.md). Every tone carries
  // white text in light and dark mode.

  /// One color per word of the word search, in the order they are found.
  static const List<Color> wordTones = [
    Color(0xFFD2453A),
    Color(0xFFA85A00),
    Color(0xFF2C7F2A),
    Color(0xFF0B7C80),
    Color(0xFF2B6FD0),
    Color(0xFF7B4BC4),
  ];

  static Color wordTone(int index) => wordTones[index % wordTones.length];

  /// The four options of a daily challenge question (A, B, C and D).
  static const List<Color> optionTones = [
    Color(0xFF2B6FD0),
    Color(0xFF7B4BC4),
    Color(0xFF0B7C80),
    Color(0xFFA85A00),
  ];

  static const Color answerRight = Color(0xFF23813A);
  static const Color answerWrong = Color(0xFFC93A33);
  static const Color flameOuter = Color(0xFFF0602F);
  static const Color flameInner = Color(0xFFFFC23D);

  /// Sky and hills behind a word search being played.
  static WordSkyColors wordSky(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.light) {
      return (
        sky: const Color(0xFFCFEAF7),
        hill: const Color(0xFFA9D98A),
        hillDeep: const Color(0xFF7FC160),
        cloud: Colors.white,
        card: Colors.white,
        muted: const Color(0xFF4C5F6B),
        dot: const Color(0xFFA9CFE2),
      );
    }
    return (
      sky: const Color(0xFF0F2230),
      hill: const Color(0xFF1F4630),
      hillDeep: const Color(0xFF173726),
      cloud: const Color(0xFF1C3647),
      card: const Color(0xFF172A37),
      muted: const Color(0xFFA9BCC7),
      dot: const Color(0xFF345062),
    );
  }

  /// The sunrise behind a daily challenge question: amber by day, violet
  /// before dawn in dark mode.
  static DawnColors dawn(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.light) {
      return (
        sky: const Color(0xFFFFB84D),
        sun: const Color(0xFFFFE39A),
        ray: const Color(0xFFFFD06E),
        ink: const Color(0xFF42230A),
        muted: const Color(0xFF6B3D12),
        track: const Color(0xFFE99A26),
        action: const Color(0xFF42230A),
        onAction: Colors.white,
        actionFill: const Color(0xFFA85A00),
      );
    }
    return (
      sky: const Color(0xFF35214F),
      sun: const Color(0xFFB9502C),
      ray: const Color(0xFF6D3F63),
      ink: const Color(0xFFFFF1DC),
      muted: const Color(0xFFE3C9D8),
      track: const Color(0xFF7A5590),
      action: const Color(0xFFFFB84D),
      onAction: const Color(0xFF2B1500),
      actionFill: const Color(0xFFFFE39A),
    );
  }

  /// Landscape behind the word search map: sky, two hills, trees and their
  /// trunks, clouds, the white band of the path and its dots (walked / ahead).
  /// The only place where the app paints scenery; dark mode gets night tones.
  static MapSceneColors mapScene(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.light) {
      return (
        sky: const Color(0xFFF4F9EF),
        hill: const Color(0xFFE3EFD7),
        hillDeep: const Color(0xFFD3E6C2),
        tree: const Color(0xFFBFD9A8),
        trunk: const Color(0xFFA3C48A),
        cloud: Colors.white,
        band: Colors.white.withValues(alpha: 0.9),
        walked: const Color(0xFF8FBF6C),
        ahead: const Color(0xFFC4C4C4),
      );
    }
    return (
      sky: const Color(0xFF141C16),
      hill: const Color(0xFF1C2A1F),
      hillDeep: const Color(0xFF223426),
      tree: const Color(0xFF2E4733),
      trunk: const Color(0xFF3A5A40),
      cloud: Colors.white.withValues(alpha: 0.06),
      band: Colors.white.withValues(alpha: 0.07),
      walked: const Color(0xFF6FA352),
      ahead: const Color(0xFF4E4E4E),
    );
  }

  /// Gold, silver and bronze of the first three places on a podium: `ring`
  /// borders the avatar, `soft` fills the avatar and the step, `ink` is their
  /// text. In dark mode the soft fill becomes a translucent tint of the ring
  /// and the text the ring itself. Null from the fourth place on.
  static ({Color ring, Color soft, Color ink, Color leaf})? medalTone(BuildContext context, int rank) {
    final tone = switch (rank) {
      1 => (ring: medalGold, soft: medalGoldSoft, ink: medalGoldInk, leaf: medalGoldLeaf),
      2 => (ring: medalSilver, soft: medalSilverSoft, ink: medalSilverInk, leaf: medalSilverLeaf),
      3 => (ring: medalBronze, soft: medalBronzeSoft, ink: medalBronzeInk, leaf: medalBronzeLeaf),
      _ => null,
    };
    if (tone == null || Theme.of(context).brightness == Brightness.light) return tone;
    return (ring: tone.ring, soft: tone.ring.withValues(alpha: 0.18), ink: tone.ring, leaf: tone.leaf);
  }

  /// Returns [lightBg] (or a soft tint) in light mode and a dark-surface
  /// equivalent in dark mode so badges and icon containers blend in.
  static Color adaptiveTintedBg(
    BuildContext context,
    Color baseColor, {
    Color? lightBg,
  }) {
    if (Theme.of(context).brightness == Brightness.light) {
      return lightBg ?? baseColor.withValues(alpha: 0.12);
    }
    if (baseColor == textSecondary || baseColor.computeLuminance() < 0.1) {
      return const Color(0xFF262626);
    }
    return baseColor.withValues(alpha: 0.18);
  }

  // Helper to determine if we are on a desktop layout (width >= 840)
  static const double compactBreakpoint = 600.0;
  static const double expandedBreakpoint = 840.0;
  static const double maxContentWidth = 1200.0;

  static double getPageMargin(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1100) {
      return 48.0;
    } else if (width >= expandedBreakpoint) {
      return 32.0;
    } else if (width >= compactBreakpoint) {
      return spaceMd; // Tablet margin (24.0)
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
      focusedBorder: border(color: primary, width: 1.5),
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

  // ThemeData constructors (monochrome redesign: white/black surfaces,
  // green only for active/selected states).
  static ThemeData get themeData => _buildTheme(dark: false);

  static ThemeData get darkThemeData => _buildTheme(dark: true);

  static ThemeData _buildTheme({required bool dark}) {
    final bg = dark ? const Color(0xFF000000) : background;
    final card = dark ? const Color(0xFF121212) : surfaceContainerLowest;
    final muted = dark ? const Color(0xFF1C1C1C) : surfaceMuted;
    final line = dark ? const Color(0xFF262626) : border;
    final strongLine = dark ? const Color(0xFF363636) : divider;
    final ink = dark ? const Color(0xFFF5F5F5) : textPrimary;
    final inkMuted = dark ? const Color(0xFFA8A8A8) : textSecondary;
    final active = dark ? darkActive : primary;
    final activeBg = dark ? darkActiveFill : activeFill;
    final err = dark ? const Color(0xFFFFB4AB) : error;
    final errBg = dark ? const Color(0xFF93000A) : errorFill;
    final onErrBg = dark ? const Color(0xFFFFDAD6) : onErrorContainer;
    final brightness = dark ? Brightness.dark : Brightness.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: active,
      onPrimary: dark ? const Color(0xFF0E2900) : onPrimary,
      primaryContainer: activeBg,
      onPrimaryContainer: active,
      secondary: dark ? const Color(0xFFD4D4D4) : secondary,
      onSecondary: dark ? const Color(0xFF000000) : onSecondary,
      secondaryContainer: muted,
      onSecondaryContainer: ink,
      tertiary: inkMuted,
      onTertiary: dark ? const Color(0xFF000000) : onTertiary,
      tertiaryContainer: muted,
      onTertiaryContainer: ink,
      error: err,
      onError: dark ? const Color(0xFF690005) : onError,
      errorContainer: errBg,
      onErrorContainer: onErrBg,
      surface: card,
      onSurface: ink,
      surfaceDim: dark ? const Color(0xFF000000) : surfaceDim,
      surfaceBright: dark ? const Color(0xFF262626) : surfaceBright,
      surfaceContainerLowest: card,
      surfaceContainerLow: dark ? const Color(0xFF171717) : surfaceContainerLow,
      surfaceContainer: muted,
      surfaceContainerHigh: dark ? const Color(0xFF222222) : surfaceContainerHigh,
      surfaceContainerHighest: dark ? const Color(0xFF2A2A2A) : surfaceContainerHighest,
      onSurfaceVariant: inkMuted,
      outline: strongLine,
      outlineVariant: line,
      inverseSurface: dark ? const Color(0xFFF5F5F5) : inverseSurface,
      onInverseSurface: dark ? const Color(0xFF0A0A0A) : inverseOnSurface,
      inversePrimary: dark ? primary : inversePrimary,
      surfaceTint: Colors.transparent,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
    );
    final buttonText = GoogleFonts.inter(
      fontSize: 15.0,
      fontWeight: FontWeight.w600,
    );
    final primaryButton = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(0, 48.0)),
      shape: WidgetStatePropertyAll(buttonShape),
      textStyle: WidgetStatePropertyAll(buttonText),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? muted : activeBg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? inkMuted : active,
      ),
      overlayColor: WidgetStatePropertyAll(active.withValues(alpha: 0.08)),
    );
    OutlineInputBorder fieldBorder(Color color, [double width = 1.0]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: line,
      iconTheme: IconThemeData(color: ink),
      textTheme: TextTheme(
        headlineLarge: headlineLg.copyWith(color: ink),
        headlineMedium: headlineMd.copyWith(color: ink),
        headlineSmall: headlineSm.copyWith(color: ink),
        bodyLarge: bodyLg.copyWith(color: ink),
        bodyMedium: bodyMd.copyWith(color: ink),
        bodySmall: bodySm.copyWith(color: inkMuted),
        labelMedium: labelMd.copyWith(color: ink),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: ink),
        titleTextStyle: headlineSm.copyWith(color: ink, fontSize: 18.0),
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: line, width: 1.0),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: muted,
        prefixIconColor: inkMuted,
        suffixIconColor: inkMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 12.0,
        ),
        border: fieldBorder(Colors.transparent, 0),
        enabledBorder: fieldBorder(Colors.transparent, 0),
        focusedBorder: fieldBorder(active, 1.5),
        errorBorder: fieldBorder(err),
        focusedErrorBorder: fieldBorder(err, 1.5),
        labelStyle: GoogleFonts.inter(fontSize: 14.0, color: inkMuted),
        floatingLabelStyle: GoogleFonts.inter(fontSize: 14.0, color: ink),
        hintStyle: GoogleFonts.inter(fontSize: 14.0, color: inkMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
      filledButtonTheme: FilledButtonThemeData(style: primaryButton),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: ink,
          minimumSize: const Size(0, 48.0),
          side: BorderSide(color: strongLine, width: 1.0),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: ink),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ink,
        foregroundColor: bg,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: activeBg,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? active : ink,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => GoogleFonts.inter(
            fontSize: 11.0,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: s.contains(WidgetState.selected) ? active : ink,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: bg,
        indicatorColor: activeBg,
        selectedIconTheme: IconThemeData(color: active),
        unselectedIconTheme: IconThemeData(color: ink),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: active,
        unselectedLabelColor: inkMuted,
        indicatorColor: active,
        dividerColor: line,
        labelStyle: GoogleFonts.inter(fontSize: 14.0, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
      ),
      // Chips (filters, choices): pill, no border, no checkmark.
      // Inactive = muted fill + ink label; selected = active fill + green label.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? activeBg : muted,
        ),
        backgroundColor: muted,
        disabledColor: muted,
        selectedColor: activeBg,
        secondarySelectedColor: activeBg,
        showCheckmark: false,
        checkmarkColor: active,
        side: BorderSide.none,
        elevation: 0,
        pressElevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
        labelPadding: EdgeInsets.zero,
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.inter(
          fontSize: 13.0,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        secondaryLabelStyle: GoogleFonts.inter(
          fontSize: 13.0,
          fontWeight: FontWeight.w600,
          color: active,
        ),
        brightness: brightness,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? activeBg : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? active : ink,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: strongLine)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ink,
        textColor: ink,
        selectedColor: active,
        selectedTileColor: activeBg,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? active : inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? activeBg : muted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? active : strongLine,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: active,
        linearTrackColor: muted,
        circularTrackColor: Colors.transparent,
      ),
      extensions: [dark ? AppSidebarTheme.dark : AppSidebarTheme.light],
    );
  }
}
