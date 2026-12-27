import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../../providers/word_search_map_provider.dart';
import 'ws_map_bar.dart';
import 'ws_map_extras.dart';
import 'ws_map_guide.dart';
import 'ws_map_path.dart';
import 'ws_map_play_button.dart';
import 'ws_map_world.dart';
import 'ws_trail.dart';

/// The map: the member's stars and the world on top, its trail in the middle
/// and the button to play always in sight. Back from a level it shows first
/// what the member left and then plays the journey to where they are now.
class WsMapBody extends StatefulWidget {
  final WordSearchMapProvider provider;
  final void Function(int levelId) onOpen;

  const WsMapBody({super.key, required this.provider, required this.onOpen});

  @override
  State<WsMapBody> createState() => _WsMapBodyState();
}

class _WsMapBodyState extends State<WsMapBody> with SingleTickerProviderStateMixin, WsMapGuide {
  WsTrail? _trail;

  @override
  Widget build(BuildContext context) {
    read();
    final map = provider.map.value!;
    return AnimatedBuilder(
      animation: journey.clock,
      // The trail listens on its own.
      child: Expanded(child: RefreshIndicator(onRefresh: provider.refresh, child: LayoutBuilder(builder: _path))),
      builder: (context, path) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(10, 12, 10, 0), child: WsMapBar(stars: map.stats.totalStars - journey.starsWaiting)),
        _world(map),
        path!,
        _narrow(const EdgeInsets.fromLTRB(16, 8, 16, 18), WsMapPlayButton(next: map.next, onPressed: () => widget.onOpen(map.next!.id))),
      ]),
    );
  }

  /// As wide as the trail, on tablets and computers too.
  Widget _narrow(EdgeInsets padding, Widget child) =>
      Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 390), child: Padding(padding: padding, child: child)));

  Widget _world(WordSearchMap map) {
    final index = map.worlds.indexWhere((w) => w.id == provider.selectedWorldId);
    if (index < 0) return const SizedBox.shrink();
    return _narrow(
      const EdgeInsets.fromLTRB(16, 12, 16, 0),
      WsMapWorld(
        world: map.worlds[index],
        done: map.worlds[index].completedCount - journey.levelsWaiting,
        onPrevious: index > 0 ? () => provider.moveWorld(-1) : null,
        onNext: index < map.worlds.length - 1 ? () => provider.moveWorld(1) : null,
      ),
    );
  }

  Widget _path(BuildContext context, BoxConstraints box) {
    final now = frame;
    final count = now?.levels.length ?? 0;
    final gate = now?.following != null;
    final width = math.min(358.0, box.maxWidth - 32);
    if (count > 0 && !(_trail?.fits(width, count, gate: gate) ?? false)) _trail = WsTrail(width, count, gate: gate);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          WsMapExtras(provider: provider, onOpen: widget.onOpen),
          if (now != null && count == 0) const Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
          if (now != null && count > 0)
            WsMapPath(frame: now, journey: journey, trail: _trail!, focusKey: focusKey, onLevel: (l) => widget.onOpen(l.id), onGate: _enter),
        ]),
      ),
    );
  }

  /// The first level of the next world if it is the member's, or its map.
  void _enter() {
    final next = provider.map.value?.next;
    if (next != null && next.playable && frame?.pin == frame?.gate) return widget.onOpen(next.id);
    provider.moveWorld(1);
  }
}
