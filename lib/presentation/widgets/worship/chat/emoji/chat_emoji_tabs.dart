import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/emoji.dart';
import 'chat_emoji_groups.dart';

/// The row of category tabs; the selected one is green.
class ChatEmojiTabs extends StatelessWidget {
  final EmojiGroup? selected;
  final ValueChanged<EmojiGroup?> onSelect;

  const ChatEmojiTabs({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
        child: Row(
          children: [
            for (final group in chatEmojiTabs)
              Expanded(
                child: Semantics(
                  selected: group == selected,
                  child: IconButton(
                    tooltip: context.tr(chatEmojiTabLabel(group)),
                    isSelected: group == selected,
                    onPressed: () => onSelect(group),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(32, 44),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: group == selected ? cs.primaryContainer : null,
                    ),
                    color: group == selected ? cs.primary : cs.onSurfaceVariant,
                    icon: Icon(chatEmojiTabIcon(group), size: 20),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
