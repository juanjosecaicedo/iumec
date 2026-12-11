import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';

/// A world the member cannot enter yet, and the stars it asks for.
class WsLockedNote extends StatelessWidget {
  final WordSearchWorldSummary world;

  const WsLockedNote({super.key, required this.world});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: cs.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context
                  .tr('Necesitas {req} ★ para entrar · te faltan {n}. Repite niveles para ganar más estrellas.')
                  .replaceAll('{req}', '${world.starsRequired}')
                  .replaceAll('{n}', '${world.starsMissing}'),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
