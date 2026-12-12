import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_card.dart';
import '../../../design_system.dart';

/// The word search on the home: the level to continue with and the stars.
class WsHomeCard extends StatelessWidget {
  final WordSearchMap map;
  final VoidCallback onOpen;

  const WsHomeCard({super.key, required this.map, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final next = map.next;
    final subtitle = next == null
        ? context.tr('Terminaste todos los niveles')
        : context.tr('Continúa en el nivel {n} · {world}')
            .replaceAll('{n}', '${next.number}')
            .replaceAll('{world}', next.worldTitle ?? next.title);
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(16),
      child: WsCard(
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: cs.surfaceContainer,
              child: Icon(Icons.grid_on_rounded, color: cs.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Sopa bíblica'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            const Icon(Icons.star_rounded, size: 16, color: LuminaFaithDesignSystem.starYellow),
            const SizedBox(width: 2),
            Text('${map.stats.totalStars}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
