import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';

/// "Editar mensaje" over the field, with the old text and a way out.
class WorshipChatEditBanner extends StatelessWidget {
  final WorshipChatMessage message;
  final VoidCallback onCancel;

  const WorshipChatEditBanner({
    super.key,
    required this.message,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Icon(Icons.edit_outlined, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Editar mensaje'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
                Text(
                  message.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.tr('Cancelar edición'),
            onPressed: onCancel,
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            icon: Icon(Icons.close, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
