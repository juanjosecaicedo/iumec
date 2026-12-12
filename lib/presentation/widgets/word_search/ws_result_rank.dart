import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_ranking.dart';
import '../../screens/word_search/word_search_routes.dart';

/// After a level: this week's place in the member's church and how far it
/// moved since the ranking was last opened. Opens the ranking, which plays
/// the move.
class WsResultRank extends StatelessWidget {
  final WordSearchRankPlace place;

  const WsResultRank({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final moved = place.moved;
    final text = context.tr('Ahora eres #{n} en tu sede').replaceAll('{n}', '${place.rank}');
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        onTap: () => openWordSearchRanking(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Icon(Icons.emoji_events_outlined, color: cs.onSurface),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
            if (moved != 0) ...[
              _Moved(moved: moved),
              const SizedBox(width: 8),
            ],
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}

class _Moved extends StatelessWidget {
  final int moved;

  const _Moved({required this.moved});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final up = moved > 0;
    final color = up ? cs.primary : cs.onSurfaceVariant;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: up ? cs.primaryContainer : cs.surfaceContainer, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 14, color: color),
        const SizedBox(width: 2),
        Text('${moved.abs()}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}
