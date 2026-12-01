import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "Replying to Ana" above the composer, with a button to cancel.
class CommentReplyBanner extends StatelessWidget {
  final String name;
  final VoidCallback onCancel;

  const CommentReplyBanner({super.key, required this.name, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.reply_rounded, size: 18, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.tr('Respondiendo a {name}').replaceAll('{name}', name),
            style: TextStyle(color: cs.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: context.tr('Cancelar respuesta'),
          onPressed: onCancel,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}
