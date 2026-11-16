import 'package:material_ui/material_ui.dart';

/// Theme tokens for [AppSidebar], supporting both light and dark modes
/// with WCAG AA compliant contrast.
@immutable
class AppSidebarTheme extends ThemeExtension<AppSidebarTheme> {
  final Color background;
  final Color headerBackground;
  final Color activeBackground;
  final Color activeForeground;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color scrim;
  final Color avatarBackground;
  final Color avatarForeground;
  final double iconBadgeAlpha;

  const AppSidebarTheme({
    required this.background,
    required this.headerBackground,
    required this.activeBackground,
    required this.activeForeground,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.scrim,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.iconBadgeAlpha,
  });

  static const light = AppSidebarTheme(
    background: Color(0xFFFFFFFF),
    headerBackground: Color(0xFFF3F4F5),
    activeBackground: Color(0x1F2A6C00), // Soft IUMEC green tint
    activeForeground: Color(0xFF2A6C00),
    textPrimary: Color(0xFF191C1D),
    textSecondary: Color(0xFF3F4A37),
    divider: Color(0xFFE0E0E0),
    scrim: Color(0x73000000),
    avatarBackground: Color(0xFF1E5200),
    avatarForeground: Color(0xFFFFFFFF),
    iconBadgeAlpha: 0.12,
  );

  static const dark = AppSidebarTheme(
    background: Color(0xFF1A1D1F),
    headerBackground: Color(0xFF202427),
    activeBackground: Color(0x2972DF39), // Adjusted green tint for dark surface
    activeForeground: Color(0xFF72DF39),
    textPrimary: Color(0xFFECEEEF),
    textSecondary: Color(0xFFA7B0A4),
    divider: Color(0xFF2D3236),
    scrim: Color(0x99000000),
    avatarBackground: Color(0xFF2A6C00),
    avatarForeground: Color(0xFFFFFFFF),
    iconBadgeAlpha: 0.18,
  );

  static AppSidebarTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<AppSidebarTheme>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppSidebarTheme copyWith({
    Color? background,
    Color? headerBackground,
    Color? activeBackground,
    Color? activeForeground,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? scrim,
    Color? avatarBackground,
    Color? avatarForeground,
    double? iconBadgeAlpha,
  }) {
    return AppSidebarTheme(
      background: background ?? this.background,
      headerBackground: headerBackground ?? this.headerBackground,
      activeBackground: activeBackground ?? this.activeBackground,
      activeForeground: activeForeground ?? this.activeForeground,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      scrim: scrim ?? this.scrim,
      avatarBackground: avatarBackground ?? this.avatarBackground,
      avatarForeground: avatarForeground ?? this.avatarForeground,
      iconBadgeAlpha: iconBadgeAlpha ?? this.iconBadgeAlpha,
    );
  }

  @override
  AppSidebarTheme lerp(ThemeExtension<AppSidebarTheme>? other, double t) {
    if (other is! AppSidebarTheme) return this;
    return AppSidebarTheme(
      background: Color.lerp(background, other.background, t)!,
      headerBackground:
          Color.lerp(headerBackground, other.headerBackground, t)!,
      activeBackground:
          Color.lerp(activeBackground, other.activeBackground, t)!,
      activeForeground:
          Color.lerp(activeForeground, other.activeForeground, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      avatarBackground:
          Color.lerp(avatarBackground, other.avatarBackground, t)!,
      avatarForeground:
          Color.lerp(avatarForeground, other.avatarForeground, t)!,
      iconBadgeAlpha: iconBadgeAlpha + (other.iconBadgeAlpha - iconBadgeAlpha) * t,
    );
  }
}
