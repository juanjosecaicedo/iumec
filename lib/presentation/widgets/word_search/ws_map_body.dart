import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import '../../providers/word_search_map_provider.dart';
import 'ws_level_path.dart';
import 'ws_locked_note.dart';
import 'ws_world_card.dart';

/// The world on screen with its levels, and the extra levels after the last world.
class WsMapBody extends StatelessWidget {
  final WordSearchMapProvider provider;
  final void Function(int levelId) onOpen;

  const WsMapBody({super.key, required this.provider, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final map = provider.map.value!;
    final worlds = map.worlds;
    final index = worlds.indexWhere((w) => w.id == provider.selectedWorldId);
    final world = index < 0 ? null : worlds[index];
    final levels = provider.selectedWorld?.value?.levels ?? const <WordSearchLevelNode>[];
    final locked = world?.state == WordSearchWorldState.locked;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (world != null)
          WsWorldCard(
            world: world,
            onPrevious: index > 0 ? () => provider.moveWorld(-1) : null,
            onNext: index < worlds.length - 1 ? () => provider.moveWorld(1) : null,
          ),
        if (world != null && locked && world.starsMissing > 0) ...[const SizedBox(height: 12), WsLockedNote(world: world)],
        const SizedBox(height: 12),
        if (provider.selectedWorld?.loading == true && levels.isEmpty)
          const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
        else
          WsLevelPath(levels: levels, worldLocked: locked, onOpen: (l) => onOpen(l.id)),
        if (provider.showsEndless) ...[
          const SizedBox(height: 16),
          Text(context.tr('Niveles extra'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          Text(
            context.tr('Terminaste todos los mundos. Sigue jugando niveles nuevos.'),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          WsLevelPath(levels: map.endless!, worldLocked: false, onOpen: (l) => onOpen(l.id)),
        ],
      ],
    );
  }
}
