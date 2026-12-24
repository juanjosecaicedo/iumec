import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../providers/emoji_picker_provider.dart';
import '../../../../../domain/entities/chat_sticker.dart';
import 'chat_emoji_panel.dart';
import 'chat_emoji_popover.dart';
import 'chat_emoji_toggle.dart';
import 'chat_sticker_tabs.dart';

/// How the message bar shows the emoji picker: under the field in place of the
/// keyboard on a phone, or floating over it on wider screens. Back (Android)
/// and Escape close it.
class ChatEmojiComposerParts {
  final bool open;
  final bool compact;
  final Object tapGroup;
  final EmojiPickerProvider Function() picker;
  final VoidCallback onToggle;
  final VoidCallback onClose;
  final ValueChanged<String> onEmoji;
  final VoidCallback onBackspace;

  /// With it, the picker also offers the church's stickers.
  final ValueChanged<ChatSticker>? onSticker;

  const ChatEmojiComposerParts({
    required this.open,
    required this.compact,
    required this.tapGroup,
    required this.picker,
    required this.onToggle,
    required this.onClose,
    required this.onEmoji,
    required this.onBackspace,
    this.onSticker,
  });

  Widget _panel() {
    final emojis = ChatEmojiPanel(
      picker: picker(),
      onEmoji: onEmoji,
      onBackspace: onBackspace,
    );
    final sticker = onSticker;
    if (sticker == null) return emojis;
    return ChatStickerTabs(emojis: emojis, onSticker: sticker);
  }

  Widget button() {
    final toggle = ChatEmojiToggle(
      open: open,
      showKeyboardIcon: compact,
      onPressed: onToggle,
    );
    if (compact) return toggle;
    return ChatEmojiPopover(
      open: open,
      tapGroup: tapGroup,
      onClose: onClose,
      panel: (_) => _panel(),
      child: toggle,
    );
  }

  Widget frame(BuildContext context, List<Widget> children) {
    final cs = Theme.of(context).colorScheme;
    final inline = open && compact;
    final height = (MediaQuery.sizeOf(context).height * 0.4).clamp(220.0, 320.0);
    return PopScope(
      canPop: !inline,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onClose();
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: cs.outlineVariant)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...children,
                if (inline)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: cs.outlineVariant)),
                    ),
                    child: SizedBox(height: height, child: _panel()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
