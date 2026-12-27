import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Surfaces and texts of the two games' screens ([GamePalette.of]).
typedef GameColors = ({
  Color panel,
  Color card,
  Color ink,
  Color muted,
  Color line,
  Color soft,
  Color accent,
  Color onAccent,
  Color right,
  Color rightSoft,
  Color wrong,
  Color wrongSoft,
  Color dot,
  Color tag,
  Color onTag,
});

/// The palette of the daily challenge and the Bible word search (see "The
/// games" in DESIGN.md). [of] adapts to dark mode; the rest are the colors of
/// scenes and drawings, the same in both modes and always under white text.
abstract final class GamePalette {
  static GameColors of(BuildContext context) => Theme.of(context).brightness == Brightness.light ? _light : _dark;

  static const GameColors _light = (
    panel: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF14212B),
    muted: Color(0xFF4C5F6B),
    line: Color(0xFFD5E3EA),
    soft: Color(0xFFEEF5F8),
    accent: Color(0xFF1F6F2C),
    onAccent: Color(0xFFFFFFFF),
    right: Color(0xFF23813A),
    rightSoft: Color(0xFFE2F4E2),
    wrong: Color(0xFFC93A33),
    wrongSoft: Color(0xFFFDE7E4),
    dot: Color(0xFFA9CFE2),
    tag: Color(0xFFFFF3CF),
    onTag: Color(0xFF7A5500),
  );

  static const GameColors _dark = (
    panel: Color(0xFF17131F),
    card: Color(0xFF172A37),
    ink: Color(0xFFF1F7FA),
    muted: Color(0xFFA9BCC7),
    line: Color(0xFF2A4252),
    soft: Color(0xFF20384A),
    accent: Color(0xFF7FD36A),
    onAccent: Color(0xFF0C2410),
    right: Color(0xFF2F9148),
    rightSoft: Color(0xFF1A3522),
    wrong: Color(0xFFD9534A),
    wrongSoft: Color(0xFF3F1F22),
    dot: Color(0xFF345062),
    tag: Color(0xFF3A2F14),
    onTag: Color(0xFFFFD968),
  );

  /// Text on the white pills and buttons that sit over a scene.
  static const Color inkOnWhite = Color(0xFF14212B);

  // Streak: a night with a campfire.
  static const Color night = Color(0xFF1C2547);
  static const Color nightGround = Color(0xFF131A35);
  static const Color nightTrack = Color(0xFF38426F);
  static const Color nightToday = Color(0xFFFFB38F);
  static const Color log = Color(0xFF8A4B1F);
  static const Color streakDay = Color(0xFFC2481C);
  static const Color streakNext = Color(0xFFFFE0CF);
  static const Color streakNextInk = Color(0xFF8A2F0D);

  // Missions: teal, with the chest and the shields.
  static const Color teal = Color(0xFF0B6D71);
  static const Color tealTrack = Color(0xFF07494C);
  static const Color mint = Color(0xFF8FE0D8);
  static const Color mintDeep = Color(0xFF5CC4BB);
  static const Color mintInk = Color(0xFF064B4E);
  static const Color covered = Color(0xFF0B7C80);
  static const Color wood = Color(0xFFA85A00);
  static const Color woodLight = Color(0xFFC26D0A);
  static const Color woodDeep = Color(0xFF8A4700);
  static const Color woodDark = Color(0xFF3A1D08);
  static const Color lockInk = Color(0xFF6B3D12);
  static const Color gold = Color(0xFFFFC23D);
  static const Color goldLight = Color(0xFFFFD968);
  static const Color goldPale = Color(0xFFFFE08A);

  // Badges, league, points and friends.
  static const Color blue = Color(0xFF2561BD);
  static const Color amber = Color(0xFF965000);
  static const Color wheat = Color(0xFFD98A14);
  static const Color purple = Color(0xFF3B2A7A);
  static const Color purpleDeep = Color(0xFF2B1E5C);
  static const Color rust = Color(0xFFA93A1A);
  static const Color pink = Color(0xFFB8447A);
  static const Color slate = Color(0xFF4C5F6B);
  static const Color badgeOff = Color(0xFFB9C4CC);
  static const Color badgeOffSoft = Color(0xFFE8EDF0);
  static const Color badgeOffInk = Color(0xFF8796A1);
  static const Color badgeOffPill = Color(0xFF5C6A74);

  // Podiums: violet for the daily challenge, blue for the word search.
  static const Color podiumTop = Color(0xFFF3EFFF);
  static const Color podiumViolet = Color(0xFF6A4CC4);
  static const Color podiumVioletSide = Color(0xFF53399F);
  static const Color podiumBlue = Color(0xFF2B6FD0);
  static const Color podiumBlueSide = Color(0xFF1F55A6);

  // Word search map: the walked trail and the padlock of a world.
  static const Color trail = Color(0xFF2C9A3A);
  static const Color star = Color(0xFFF2B705);
  static const Color steel = Color(0xFF7B8A94);
  static const Color keyhole = Color(0xFF6B4A00);

  // Weekly league: the scene of each division (1 Semilla … 6 Corona) and the
  // hill in front of it. The hub keeps `amber`, the one of the third.
  static const List<({Color sky, Color hill})> _league = [
    (sky: Color(0xFF6F4520), hill: Color(0xFF5C3818)),
    (sky: Color(0xFF2C6A15), hill: Color(0xFF235711)),
    (sky: amber, hill: Color(0xFF7D4300)),
    (sky: Color(0xFF4C6218), hill: Color(0xFF3E5113)),
    (sky: Color(0xFF1F5C3A), hill: Color(0xFF184A2E)),
    (sky: Color(0xFF5A30A8), hill: Color(0xFF4A268C)),
  ];

  static ({Color sky, Color hill}) leagueScene(int level) => _league[(level - 1).clamp(0, _league.length - 1)];

  // Friend challenges: what goes darker than the cover they picked, and the
  // steps of the podium over it.
  static const Map<String, ({Color deep, Color front, Color side})> _covers = {
    'flame': (deep: Color(0xFF173B21), front: Color(0xFF2E7A43), side: Color(0xFF246236)),
    'star': (deep: Color(0xFF152F58), front: Color(0xFF3465AE), side: Color(0xFF2A5290)),
    'bible': (deep: Color(0xFF5E2D09), front: Color(0xFFA85A1E), side: Color(0xFF8A4816)),
    'crown': (deep: Color(0xFF38205C), front: Color(0xFF6D3FC4), side: Color(0xFF56309D)),
    'mountain': (deep: Color(0xFF0B424B), front: Color(0xFF1B7F8C), side: Color(0xFF146770)),
    'leaf': (deep: Color(0xFF2C2C2C), front: Color(0xFF5E5E5E), side: Color(0xFF4C4C4C)),
  };

  static ({Color deep, Color front, Color side}) cover(String cover) => _covers[cover] ?? _covers['star']!;

  /// The lanes of the teams in a friend challenge; the member's is `gold`.
  static const List<Color> lanes = [mint, coral, lilac];
  static const Color coral = Color(0xFFFF9B7A);
  static const Color lilac = Color(0xFFC9B6FF);
  static const Color cupShade = Color(0xFFE0A21A);
  static const Color paperLine = Color(0xFFC9D6DC);

  // Cells: a house in the green of its hub card.
  static const Color cell = Color(0xFF2C7F2A);
  static const Color cellDeep = Color(0xFF1F5F1E);
  static const Color cellBar = Color(0xFF3F8F1F);
  static const Color wall = Color(0xFFF3E3C3);

  /// Inter at an exact size and real weight, on one natural line.
  static TextStyle text(double size, {FontWeight weight = FontWeight.w400, double? height, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, height: height, letterSpacing: 0, color: color);

  /// Plus Jakarta Sans in extra bold, for the titles and big numbers.
  static TextStyle title(double size, {double? height, Color? color}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: FontWeight.w800, height: height, letterSpacing: 0, color: color);

  /// Figures that count without moving their neighbors.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}
