import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import 'reaction_tray_item.dart';
import 'story_glass_surface.dart';

/// Always-visible row of reactions in a frosted glass pill. The hovered or
/// pressed one grows while the others shrink a little (Facebook style).
class ReactionTray extends StatefulWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  /// True while a reaction is hovered, pressed or focused (pauses the story).
  final ValueChanged<bool> onActiveChanged;

  const ReactionTray({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onActiveChanged,
  });

  @override
  State<ReactionTray> createState() => _ReactionTrayState();
}

class _ReactionTrayState extends State<ReactionTray> {
  int? _active;

  void _onActive(int index, bool active) {
    final next = active ? index : (_active == index ? null : _active);
    if (next == _active) return;
    final wasActive = _active != null;
    setState(() => _active = next);
    if (wasActive != (next != null)) widget.onActiveChanged(next != null);
  }

  @override
  Widget build(BuildContext context) {
    const types = dailyVerseReactionTypes;
    return Semantics(
      container: true,
      label: context.tr('Reaccionar a la historia'),
      child: StoryGlassSurface(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < types.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                child: ReactionTrayItem(
                  type: types[i],
                  index: i,
                  selected: widget.selected == types[i],
                  dimmed: _active != null && _active != i,
                  onTap: () => widget.onSelected(types[i]),
                  onActiveChanged: (active) => _onActive(i, active),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
