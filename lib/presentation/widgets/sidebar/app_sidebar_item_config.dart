import 'package:material_ui/material_ui.dart';

/// Typed configuration for a single navigation item in [AppSidebar].
class AppSidebarItemConfig {
  final String id;
  final String labelKey;
  final IconData icon;
  final Color color;
  final int tabIndex;

  const AppSidebarItemConfig({
    required this.id,
    required this.labelKey,
    required this.icon,
    required this.color,
    required this.tabIndex,
  });

  /// Resolves an accessible icon color for light or dark surfaces.
  Color resolveIconColor(Brightness brightness) {
    if (brightness == Brightness.light) return color;
    return Color.lerp(color, Colors.white, 0.38)!;
  }
}
