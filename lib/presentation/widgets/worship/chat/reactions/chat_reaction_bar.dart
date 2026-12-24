import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_reaction.dart';
import 'chat_emoji_style.dart';

/// The 6 quick reactions and «+»; the member's own one is tinted.
class ChatReactionBar extends StatelessWidget {
  final String? mine;
  final ValueChanged<String> onPick;
  final VoidCallback onMore;

  const ChatReactionBar({super.key, required this.mine, required this.onPick, required this.onMore});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      elevation: 6,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final emoji in quickChatReactions)
              Semantics(
                selected: emoji == mine,
                child: IconButton(
                  tooltip: context.tr(emoji == mine ? 'Quitar tu reacción {emoji}' : 'Reaccionar con {emoji}')
                      .replaceAll('{emoji}', emoji),
                  onPressed: () => onPick(emoji),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    backgroundColor: emoji == mine ? cs.primaryContainer : null,
                  ),
                  icon: Text(emoji, textScaler: TextScaler.noScaling, style: chatEmojiStyle(24)),
                ),
              ),
            IconButton(
              tooltip: context.tr('Más reacciones'),
              onPressed: onMore,
              style: IconButton.styleFrom(
                minimumSize: const Size(44, 44),
                backgroundColor: cs.surfaceContainer,
                foregroundColor: cs.onSurfaceVariant,
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
