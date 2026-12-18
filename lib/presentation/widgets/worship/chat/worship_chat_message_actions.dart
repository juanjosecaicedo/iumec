import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../providers/worship_conversation_provider.dart';

/// Asks how to delete [message]: null if cancelled, true for everyone.
Future<bool?> askDeleteWorshipChatMessage(
  BuildContext context,
  WorshipChatMessage message,
) => showModalBottomSheet<bool>(
  context: context,
  showDragHandle: true,
  builder: (sheet) {
    final cs = Theme.of(sheet).colorScheme;
    final forEveryone = message.canDeleteForEveryone && !message.isDeleted;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(sheet.tr('¿Eliminar este mensaje?'), style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              sheet.tr(
                forEveryone
                    ? 'Si lo eliminas para todos, nadie podrá verlo y quedará el aviso «Se eliminó este mensaje».'
                    : 'Dejará de aparecerte solo a ti. Los demás lo seguirán viendo.',
              ),
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            if (forEveryone) ...[
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.errorContainer,
                  foregroundColor: cs.onErrorContainer,
                ),
                onPressed: () => Navigator.of(sheet).pop(true),
                child: Text(sheet.tr('Eliminar para todos')),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton(
              onPressed: () => Navigator.of(sheet).pop(false),
              child: Text(sheet.tr('Eliminar para mí')),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(sheet).pop(),
              child: Text(sheet.tr('Cancelar')),
            ),
          ],
        ),
      ),
    );
  },
);

/// Asks, deletes and says how it went.
Future<void> deleteWorshipChatMessage(
  BuildContext context,
  WorshipConversationProvider provider,
  WorshipChatMessage message,
) async {
  final forEveryone = await askDeleteWorshipChatMessage(context, message);
  if (forEveryone == null || !context.mounted) return;
  final error = await provider.delete(message, forEveryone: forEveryone);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(context.tr(error ?? 'Mensaje eliminado'))),
  );
}
