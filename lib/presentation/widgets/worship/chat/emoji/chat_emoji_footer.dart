import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Bottom line of the picker: how to change a tone, and a delete key.
class ChatEmojiFooter extends StatelessWidget {
  final VoidCallback onBackspace;

  const ChatEmojiFooter({super.key, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 2, 6, 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Mantén pulsado un emoji para cambiar el tono'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ),
            IconButton(
              tooltip: context.tr('Borrar'),
              onPressed: onBackspace,
              style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
              icon: Icon(Icons.backspace_outlined, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
