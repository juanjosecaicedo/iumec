import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_chat_message.dart';
import 'chat_overlay_pick.dart';
import 'chat_reaction_bar.dart';

export 'chat_overlay_pick.dart';

/// As in WhatsApp: the chat dims, the reactions sit over the message and the
/// options under it. A tap outside closes it.
Future<ChatOverlayPick<T>?> showChatMessageOverlay<T>(
  BuildContext context, {
  required WorshipChatMessage message,
  required bool mine,
  required String? myEmoji,
  required List<ChatOverlayItem<T>> items,
  bool reactions = true,
}) => showDialog<ChatOverlayPick<T>>(
  context: context,
  barrierColor: Colors.black.withValues(alpha: 0.38),
  builder: (dialog) {
    final cs = Theme.of(dialog).colorScheme;
    final align = mine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final text = message.sticker != null
        ? dialog.tr('Sticker')
        : message.body.isEmpty
        ? dialog.tr('Archivo adjunto')
        : message.body;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: align,
          children: [
            if (reactions)
              ChatReactionBar(
                mine: myEmoji,
                onPick: (e) => Navigator.of(dialog).pop(ChatOverlayPick<T>(emoji: e)),
                onMore: () => Navigator.of(dialog).pop(ChatOverlayPick<T>(more: true)),
              ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? cs.onSurface : cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  text,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, color: mine ? cs.surface : cs.onSurface),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: cs.surface,
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: 240,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in items)
                      ListTile(
                        minTileHeight: 48,
                        title: Text(dialog.tr(item.label), style: TextStyle(color: item.danger ? cs.error : cs.onSurface)),
                        trailing: Icon(item.icon, size: 20, color: item.danger ? cs.error : cs.onSurfaceVariant),
                        onTap: () => Navigator.of(dialog).pop(ChatOverlayPick<T>(action: item.value)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
