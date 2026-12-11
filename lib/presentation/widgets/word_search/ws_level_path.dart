import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_map.dart';
import 'ws_level_node.dart';

/// The levels of a world as a winding path, the first at the top.
class WsLevelPath extends StatelessWidget {
  final List<WordSearchLevelNode> levels;

  /// The world is closed to the member (not enough stars yet).
  final bool worldLocked;
  final void Function(WordSearchLevelNode level) onOpen;

  const WsLevelPath({super.key, required this.levels, required this.worldLocked, required this.onOpen});

  static const _aligns = [Alignment.centerLeft, Alignment.center, Alignment.centerRight, Alignment.center];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < levels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 6),
            child: Align(
              alignment: _aligns[i % _aligns.length],
              child: WsLevelNode(
                level: levels[i],
                locked: worldLocked || levels[i].state == WordSearchNodeState.locked,
                onTap: _canOpen(levels[i]) ? () => onOpen(levels[i]) : null,
              ),
            ),
          ),
      ],
    );
  }

  bool _canOpen(WordSearchLevelNode level) =>
      level.state == WordSearchNodeState.completed || (level.state == WordSearchNodeState.next && !worldLocked);
}
