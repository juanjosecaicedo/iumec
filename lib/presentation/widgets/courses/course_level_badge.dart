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
          const Color(0xFFFEF3C7),
          const Color(0xFFB45309),
          context.tr('Intermedio'),
        ),
      'advanced' => (
          const Color(0xFFF3E8FF),
          const Color(0xFF6D28D9),
          context.tr('Avanzado'),
        ),
      _ => (
          const Color(0xFFE8F5E9),
          const Color(0xFF2A6C00),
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
