import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_map.dart';
import 'ws_map_frame.dart';
import 'ws_map_gate.dart';
import 'ws_map_journey.dart';
import 'ws_map_node.dart';
import 'ws_map_pin.dart';
import 'ws_trail.dart';
import 'ws_trail_painter.dart';

/// The levels of the world on their trail, with the gate of the next world
/// and the member's pin. While a [journey] plays, everything starts as the
/// member left it. [focusKey] marks where the map should look.
class WsMapPath extends StatelessWidget {
  final WsMapFrame frame;
  final WsMapJourney journey;
  final WsTrail trail;
  final GlobalKey focusKey;
  final ValueChanged<WordSearchLevelNode> onLevel;
  final VoidCallback onGate;

  const WsMapPath({super.key, required this.frame, required this.journey, required this.trail, required this.focusKey, required this.onLevel, required this.onGate});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return SizedBox(
      width: trail.width,
      height: trail.height,
      child: AnimatedBuilder(
        animation: journey.clock,
        builder: (context, _) {
          final trip = journey.trip;
          final pin = frame.pin;
          // Without a pin the world is behind the member, or still closed.
          final reached = pin ?? (frame.levels.any((l) => l.state != WordSearchNodeState.completed) ? 0 : frame.levels.length - 1);
          final from = trip?.start ?? reached, to = trip?.end ?? reached;
          final at = trail.between(from, to, journey.walk);
          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(painter: WsTrailPainter(trail: trail, green: trail.between(from, to, journey.trail), band: c.card, ahead: c.dot)),
            ),
            for (var i = 0; i < frame.levels.length; i++) _level(i, trip),
            if (trail.gate) ..._gate(),
            if (pin != null) ...[
              Positioned.fromRect(rect: Rect.fromCenter(center: trail.points[journey.running && !journey.walking ? from : to], width: 1, height: 1), child: SizedBox(key: focusKey)),
              _pin(trail.at(at)),
            ],
          ]);
        },
      ),
    );
  }

  Widget _pin(Offset at) => Positioned(left: at.dx - 24, top: at.dy - 34 - 56, child: WsMapPin(walking: journey.walking));

  /// Centres a node on its point of the trail.
  Widget _node(int point, WsMapNode node) {
    final at = trail.points[point];
    final size = WsMapNode.sizeOf(node.look);
    return Positioned(left: at.dx - 50, top: at.dy - size / 2, width: 100, child: Center(heightFactor: 1, child: node));
  }

  Widget _level(int i, WsMapTrip? trip) {
    final level = frame.levels[i];
    final done = level.state == WordSearchNodeState.completed;
    final arriving = trip != null && trip.walks && i == trip.end && !journey.arrived;
    final leaving = journey.running && i == trip!.start;
    final next = level.state == WordSearchNodeState.next && frame.pin != null;
    final look = leaving || (next && !arriving) ? WsNodeLook.next : (done ? WsNodeLook.done : WsNodeLook.ahead);
    return _node(
      i,
      WsMapNode(
        number: level.number,
        look: look,
        stars: look == WsNodeLook.ahead ? null : journey.starsOf(i, level.stars),
        fresh: next && journey.arrived && trip!.walks,
        onTap: done || next ? () => onLevel(level) : null,
      ),
    );
  }

  List<Widget> _gate() {
    final world = frame.following!;
    final open = frame.gateOpen && journey.broken;
    final here = frame.pin == frame.gate;
    final there = here && !journey.running;
    final lock = Offset(trail.width / 2, trail.points[frame.levels.length - 1].dy - WsTrail.lockUp);
    final look = journey.breaking ? WsLockLook.breaking : (open ? WsLockLook.gone : (journey.shaking ? WsLockLook.shaking : WsLockLook.closed));
    return [
      _node(
        frame.gate,
        WsMapNode(number: world.firstNumber, look: there ? WsNodeLook.next : WsNodeLook.ahead, fresh: there && journey.arrived, onTap: open ? onGate : null),
      ),
      Positioned(left: lock.dx + 20, top: lock.dy - 104, width: trail.width / 2 - 16, child: WsMapSign(world: world, open: open, onTap: open ? onGate : null)),
      Positioned(left: lock.dx - 28, top: lock.dy - 84, child: WsMapLock(look: look)),
    ];
  }
}
