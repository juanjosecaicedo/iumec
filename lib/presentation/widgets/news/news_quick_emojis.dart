import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../worship/chat/reactions/chat_emoji_style.dart';

/// Emojis to add to the comment with one tap.
class NewsQuickEmojis extends StatelessWidget {
  static const emojis = ['🙏', '❤️', '🙌', '🔥', '👏', '😢', '😍', '😂'];

  final ValueChanged<String> onPick;
  const NewsQuickEmojis({super.key, required this.onPick});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final emoji in emojis)
        Expanded(
          child: Semantics(
            button: true,
            label: '${context.tr('Agregar')} $emoji',
            excludeSemantics: true,
            onTap: () => onPick(emoji),
            child: InkResponse(
              radius: 24,
              // Typing goes on: the keyboard stays as it was.
              canRequestFocus: false,
              onTap: () => onPick(emoji),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Text(emoji, textScaler: TextScaler.noScaling, style: chatEmojiStyle(25)),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
