import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';
import '../../providers/word_search_map_provider.dart';
import 'ws_level_path.dart';
import 'ws_locked_note.dart';
import 'ws_map_scene.dart';
import 'ws_world_card.dart';

/// The world on screen with its levels climbing upward, the locked world it
/// leads to at the top, and the extra levels after the last world. Opens
/// scrolled to the level to play.
class WsMapBody extends StatefulWidget {
  final WordSearchMapProvider provider;
  final void Function(int levelId) onOpen;

  const WsMapBody({super.key, required this.provider, required this.onOpen});

  @override
  State<WsMapBody> createState() => _WsMapBodyState();
}

class _WsMapBodyState extends State<WsMapBody> {
  static const double _maxWidth = 640;
  final _nextKey = GlobalKey();
  String? _scrolledTo;

  void _scrollToNext(String target) {
    if (_scrolledTo == target) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _nextKey.currentContext;
      if (ctx == null || !mounted) return;
      _scrolledTo = target;
      Scrollable.ensureVisible(ctx, alignment: 0.6, duration: const Duration(milliseconds: 300));
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final map = provider.map.value!;
    final worlds = map.worlds;
    final index = worlds.indexWhere((w) => w.id == provider.selectedWorldId);
    final world = index < 0 ? null : worlds[index];
    final following = index >= 0 && index < worlds.length - 1 ? worlds[index + 1] : null;
    final levels = provider.selectedWorld?.value?.levels ?? const <WordSearchLevelNode>[];
    final locked = world?.state == WordSearchWorldState.locked;
    _scrollToNext('${world?.id}-${levels.length}-${map.next?.id}');

    // On tablets and computers the cards are a centred column; the landscape spans the whole width.
    final side = math.max(16.0, (MediaQuery.sizeOf(context).width - _maxWidth) / 2);
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: const EdgeInsets.only(top: 8),
        children: [
          if (world != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: WsWorldCard(
                world: world,
                onPrevious: index > 0 ? () => provider.moveWorld(-1) : null,
                onNext: following != null ? () => provider.moveWorld(1) : null,
              ),
            ),
          const SizedBox(height: 12),
          WsMapScene(
            minHeight: math.max(0.0, constraints.maxHeight - 140),
            maxWidth: _maxWidth,
            children: [
              if (provider.showsEndless) ...[
                Text(context.tr('Niveles extra'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  context.tr('Terminaste todos los mundos. Sigue jugando niveles nuevos.'),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                WsLevelPath(levels: map.endless!, worldLocked: false, nextKey: _nextKey, onOpen: (l) => widget.onOpen(l.id)),
              ],
              if (following != null && following.state == WordSearchWorldState.locked && following.starsMissing > 0) ...[
                WsLockedNote(world: following),
                const SizedBox(height: 12),
              ],
              if (world != null && locked && world.starsMissing > 0) ...[WsLockedNote(world: world), const SizedBox(height: 12)],
              if (provider.selectedWorld?.loading == true && levels.isEmpty)
                const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              else
                WsLevelPath(
                  levels: levels,
                  worldLocked: locked,
                  nextKey: provider.showsEndless ? null : _nextKey,
                  onOpen: (l) => widget.onOpen(l.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
