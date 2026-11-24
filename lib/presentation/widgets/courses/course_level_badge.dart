import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class CourseLevelBadge extends StatelessWidget {
  final String level;
  const CourseLevelBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final (lightBg, lightFg, label) = switch (level) {
      'intermediate' => (
          LuminaFaithDesignSystem.surfaceMuted,
          LuminaFaithDesignSystem.textPrimary,
          context.tr('Intermedio'),
        ),
      'advanced' => (
          LuminaFaithDesignSystem.surfaceMuted,
          LuminaFaithDesignSystem.textPrimary,
          context.tr('Avanzado'),
        ),
      _ => (
          LuminaFaithDesignSystem.surfaceMuted,
          LuminaFaithDesignSystem.textPrimary,
          context.tr('Básico'),
        ),
    };
    final bg = LuminaFaithDesignSystem.adaptiveTintedBg(
      context,
      lightFg,
      lightBg: lightBg,
    );
    final fg = LuminaFaithDesignSystem.adaptiveAccent(context, lightFg);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
