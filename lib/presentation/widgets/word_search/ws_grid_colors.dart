import 'package:material_ui/material_ui.dart';

/// Colors of the grid, taken from the theme by [WsGrid].
class WsGridColors {
  final Color text;
  final Color muted;
  final Color found;
  final Color foundText;
  final Color selection;
  final Color selectionText;
  final Color zone;
  final Color hint;

  /// The grid's colors from the theme: found words in the active green, the
  /// drag in ink, hint areas in a light gray.
  factory WsGridColors.of(ColorScheme cs) => WsGridColors(
        text: cs.onSurface,
        muted: cs.outline,
        found: cs.primaryContainer,
        foundText: cs.primary,
        selection: cs.onSurface,
        selectionText: cs.surface,
        zone: cs.surfaceContainerHigh,
        hint: cs.primary,
      );

  const WsGridColors({
    required this.text,
    required this.muted,
    required this.found,
    required this.foundText,
    required this.selection,
    required this.selectionText,
    required this.zone,
    required this.hint,
  });
}
