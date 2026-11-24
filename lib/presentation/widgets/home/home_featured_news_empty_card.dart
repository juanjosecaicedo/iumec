import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_constants.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
class HomeFeaturedNewsEmptyCard extends StatelessWidget {
  final VoidCallback onExplore;
  const HomeFeaturedNewsEmptyCard({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.adaptiveTintedBg(
                context,
                Theme.of(context).colorScheme.onSurface,
                lightBg: Theme.of(context).colorScheme.surfaceContainer,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.campaign_outlined,
              color: LuminaFaithDesignSystem.adaptiveAccent(
                context,
                Theme.of(context).colorScheme.onSurface,
              ),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('Boletín & Comunicados')} ${AppConstants.appName}',
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('Entérate de anuncios oficiales, testimonios y proyectos.'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: cs.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onExplore,
            child: Text(
              context.tr('Explorar'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
