import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_star_text.dart';

/// A world the member cannot enter yet: its name and the stars it asks for.
/// Shown above the last level of the world before it, where the path leads.
class WsLockedNote extends StatelessWidget {
  final WordSearchWorldSummary world;

  const WsLockedNote({super.key, required this.world});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = context.tr('Mundo {n} · {title}').replaceAll('{n}', '${world.order}').replaceAll('{title}', world.title);
    final needs = context
        .tr('Necesitas {req} ★ para entrar · te faltan {n}')
        .replaceAll('{req}', '${world.starsRequired}')
        .replaceAll('{n}', '${world.starsMissing}');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        // White over the map landscape, so it reads as a sign on the trail.
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: cs.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                WsStarText(needs, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
