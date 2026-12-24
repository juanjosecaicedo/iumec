import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_sticker.dart';

/// The packs as chips and the stickers of the chosen one; a tap sends it.
class ChatStickerGrid extends StatefulWidget {
  final List<ChatStickerPack> packs;
  final ValueChanged<ChatSticker> onSticker;

  const ChatStickerGrid({super.key, required this.packs, required this.onSticker});

  @override
  State<ChatStickerGrid> createState() => _ChatStickerGridState();
}

class _ChatStickerGridState extends State<ChatStickerGrid> {
  int _pack = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pack = widget.packs[_pack.clamp(0, widget.packs.length - 1)];
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            children: [
              for (final (i, p) in widget.packs.indexed)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(p.name),
                    selected: i == _pack,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _pack = i),
                  ),
                ),
            ],
          ),
        ),
        Divider(height: 1, color: cs.outlineVariant),
        Expanded(
          child: GridView.extent(
            maxCrossAxisExtent: 88,
            padding: const EdgeInsets.all(8),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (final s in pack.stickers)
                Tooltip(
                  message: s.name,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => widget.onSticker(s),
                    child: Semantics(
                      button: true,
                      label: context.tr('Enviar sticker {name}').replaceAll('{name}', s.name),
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.network(
                          // On the web the storage has no CORS: draw it as an <img> then.
                          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                          s.url,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
