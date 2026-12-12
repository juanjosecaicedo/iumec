import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_level_node.dart';
import 'ws_map_path_painter.dart';

/// The levels of a world as a winding trail that climbs: the first level at
/// the bottom and the last at the top, as in the design, joined by a dotted
/// path (green up to the level to play). [nextKey] marks the level to play,
/// so the map can scroll to it.
class WsLevelPath extends StatelessWidget {
  final List<WordSearchLevelNode> levels;

  /// The world is closed to the member (not enough stars yet).
  final bool worldLocked;
  final GlobalKey? nextKey;
  final void Function(WordSearchLevelNode level) onOpen;

  const WsLevelPath({super.key, required this.levels, required this.worldLocked, required this.onOpen, this.nextKey});

  static const _aligns = [-1.0, 0.0, 1.0, 0.0];
  static const _rowHeight = 96.0;
  static const _side = 48.0;

  /// Every circle's centre sits this far below the top of its row.
  static const _centerY = 40.0;

  static double _size(WordSearchLevelNode l) => l.state == WordSearchNodeState.next ? 64 : 50;

  @override
  Widget build(BuildContext context) {
    final scene = LuminaFaithDesignSystem.mapScene(context);
    final next = levels.indexWhere((l) => l.state == WordSearchNodeState.next);
    final walked = worldLocked ? 0 : (next >= 0 ? next + 1 : levels.length);
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      // Centres from the bottom level (index 0) up; row r counts from the top.
      final points = [
        for (var i = 0; i < levels.length; i++)
          Offset(
            switch (_aligns[i % _aligns.length]) { -1.0 => _side + _size(levels[i]) / 2, 1.0 => w - _side - _size(levels[i]) / 2, _ => w / 2 },
            (levels.length - 1 - i) * _rowHeight + _centerY,
          ),
      ];
      return CustomPaint(
        painter: WsMapPathPainter(points: points, walked: walked, band: scene.band, walkedColor: scene.walked, aheadColor: scene.ahead),
        child: Column(children: [
          for (var i = levels.length - 1; i >= 0; i--)
            SizedBox(
              key: levels[i].state == WordSearchNodeState.next ? nextKey : null,
              height: _rowHeight,
              child: Padding(
                padding: EdgeInsets.fromLTRB(_side, _centerY - _size(levels[i]) / 2, _side, 0),
                child: Align(
                  alignment: Alignment(_aligns[i % _aligns.length], -1),
                  child: WsLevelNode(
                    level: levels[i],
                    locked: worldLocked || levels[i].state == WordSearchNodeState.locked,
                    onTap: _canOpen(levels[i]) ? () => onOpen(levels[i]) : null,
                  ),
                ),
              ),
            ),
        ]),
      );
    });
  }

  bool _canOpen(WordSearchLevelNode level) =>
      level.state == WordSearchNodeState.completed || (level.state == WordSearchNodeState.next && !worldLocked);
}
