import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Returns the edited text, or null when cancelled or unchanged.
Future<String?> showCommentEditDialog(BuildContext context, String current) async {
  final controller = TextEditingController(text: current);
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('Editar comentario')),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 2,
        maxLines: 6,
        maxLength: 2000,
        textCapitalization: TextCapitalization.sentences,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(context.tr('Cancelar'))),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(context.tr('Guardar')),
        ),
      ],
    ),
  );
  controller.dispose();
  if (result == null || result.length < 2 || result == current.trim()) return null;
  return result;
}
