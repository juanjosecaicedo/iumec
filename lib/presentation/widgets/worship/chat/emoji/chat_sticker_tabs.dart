import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_sticker.dart';
import 'chat_sticker_panel.dart';

/// Emojis and stickers side by side, as in WhatsApp: two tabs over the panel.
class ChatStickerTabs extends StatefulWidget {
  final Widget emojis;
  final ValueChanged<ChatSticker> onSticker;
  final Future<List<ChatStickerPack>> Function()? load;

  const ChatStickerTabs({
    super.key,
    required this.emojis,
    required this.onSticker,
    this.load,
  });

  @override
  State<ChatStickerTabs> createState() => _ChatStickerTabsState();
}

class _ChatStickerTabsState extends State<ChatStickerTabs> {
  bool _stickers = false;

  Widget _tab(BuildContext context, String label, bool stickers) {
    final cs = Theme.of(context).colorScheme;
    final on = _stickers == stickers;
    return Expanded(
      child: Semantics(
        selected: on,
        button: true,
        child: TextButton(
          onPressed: () => setState(() => _stickers = stickers),
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
            backgroundColor: on ? cs.primaryContainer : cs.surfaceContainer,
            foregroundColor: on ? cs.primary : cs.onSurfaceVariant,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(context.tr(label), style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              _tab(context, 'Emojis', false),
              const SizedBox(width: 6),
              _tab(context, 'Stickers', true),
            ],
          ),
        ),
        Expanded(
          child: _stickers
              ? ChatStickerPanel(onSticker: widget.onSticker, load: widget.load)
              : widget.emojis,
        ),
      ],
    );
  }
}
