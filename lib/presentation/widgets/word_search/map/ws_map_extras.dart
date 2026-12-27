import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../../providers/word_search_map_provider.dart';
import 'ws_map_node.dart';

/// The levels after the last world, made without end: the newest on top.
class WsMapExtras extends StatelessWidget {
  final WordSearchMapProvider provider;
  final void Function(int levelId) onOpen;

  const WsMapExtras({super.key, required this.provider, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final levels = provider.showsEndless ? provider.map.value?.endless : null;
    if (levels == null) return const SizedBox.shrink();
    final c = GamePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 358),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Text(context.tr('Niveles extra'), style: GamePalette.text(17, weight: FontWeight.w700, color: c.ink)),
              const SizedBox(height: 2),
              Text(
                context.tr('Terminaste todos los mundos. Sigue jugando niveles nuevos.'),
                textAlign: TextAlign.center,
                style: GamePalette.text(13, color: c.muted),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 20, runSpacing: 16, children: [
            for (final level in levels) _node(level),
          ]),
        ]),
      ),
    );
  }

  Widget _node(WordSearchLevelNode level) {
    final look = switch (level.state) {
      WordSearchNodeState.completed => WsNodeLook.done,
      WordSearchNodeState.next => WsNodeLook.next,
      WordSearchNodeState.locked => WsNodeLook.ahead,
    };
    return WsMapNode(
      number: level.number,
      look: look,
      stars: look == WsNodeLook.ahead ? null : level.stars,
      onTap: look == WsNodeLook.ahead ? null : () => onOpen(level.id),
    );
  }
}
