import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Shown once every question of the day has been answered.
class ChallengeCompletedBanner extends StatelessWidget {
  const ChallengeCompletedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline_rounded, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr('¡Completaste el reto de hoy! Vuelve mañana.'),
              style: TextStyle(fontWeight: FontWeight.w600, color: cs.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
