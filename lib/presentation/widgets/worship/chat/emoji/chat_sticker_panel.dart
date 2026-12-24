import 'package:material_ui/material_ui.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_sticker.dart';
import '../../../../../domain/usecases/get_chat_stickers_usecase.dart';
import 'chat_sticker_grid.dart';

/// The church's stickers, one tab per pack. They are read once per session.
class ChatStickerPanel extends StatefulWidget {
  final ValueChanged<ChatSticker> onSticker;
  final Future<List<ChatStickerPack>> Function()? load;

  const ChatStickerPanel({super.key, required this.onSticker, this.load});

  static Future<List<ChatStickerPack>>? _cache;

  @override
  State<ChatStickerPanel> createState() => _ChatStickerPanelState();
}

class _ChatStickerPanelState extends State<ChatStickerPanel> {
  late Future<List<ChatStickerPack>> _packs = _fetch();

  Future<List<ChatStickerPack>> _fetch({bool again = false}) {
    final load = widget.load;
    if (load != null) return load();
    if (again) ChatStickerPanel._cache = null;
    return ChatStickerPanel._cache ??= sl<GetChatStickersUseCase>()().catchError(
      (Object e) {
        ChatStickerPanel._cache = null;
        throw e;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<ChatStickerPack>>(
      future: _packs,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final packs = snap.data;
        if (packs == null) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _packs = _fetch(again: true)),
              child: Text(context.tr('No se pudieron cargar los stickers. Reintentar')),
            ),
          );
        }
        if (packs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                context.tr('Tu iglesia aún no tiene stickers.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          );
        }
        return ChatStickerGrid(packs: packs, onSticker: widget.onSticker);
      },
    );
  }
}
