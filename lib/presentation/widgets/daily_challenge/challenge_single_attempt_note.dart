import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Reminds the member there is one attempt and no time limit.
class ChallengeSingleAttemptNote extends StatelessWidget {
  final bool isPractice;

  const ChallengeSingleAttemptNote({super.key, this.isPractice = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isPractice
                  ? context.tr('Es práctica: no suma puntos ni racha.')
                  : context.tr('Tienes un solo intento. Tómate tu tiempo, no hay límite.'),
              style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
