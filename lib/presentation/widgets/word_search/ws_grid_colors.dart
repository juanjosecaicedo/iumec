import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Colors of the grid: letters from the theme and, over them, the strokes in
/// the words' own tones (`LuminaFaithDesignSystem.wordTones`).
class WsGridColors {
  final Color text;
  final Color muted;
  final Color onStroke;
  final Color missed;
  final Color zone;
  final Color hint;

  const WsGridColors({
    required this.text,
    required this.muted,
    required this.onStroke,
    required this.missed,
    required this.zone,
    required this.hint,
  });

  factory WsGridColors.of(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return WsGridColors(
      text: cs.onSurface,
      muted: cs.outline,
      onStroke: Colors.white,
      missed: LuminaFaithDesignSystem.textSecondary,
      zone: LuminaFaithDesignSystem.starYellow.withValues(alpha: 0.22),
      hint: LuminaFaithDesignSystem.starYellow,
    );
  }
}
