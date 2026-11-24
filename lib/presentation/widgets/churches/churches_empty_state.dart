import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';

class ChurchesEmptyState extends StatelessWidget {
  final bool hasQuery;
  const ChurchesEmptyState({super.key, required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_outlined,
                size: 32,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery
                  ? 'No se encontraron iglesias'
                  : 'No hay iglesias disponibles',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 8),
              Text(
                context.tr('Intenta buscar con otros términos.'),
                style: Theme.of(context).textTheme.bodySmall!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
