import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Asks for a folder name (60 characters at most). Null when cancelled.
Future<String?> showSongFolderNameDialog(
  BuildContext context, {
  String initial = '',
}) {
  final controller = TextEditingController(text: initial);
  final formKey = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(
        context.tr(initial.isEmpty ? 'Crear carpeta' : 'Renombrar carpeta'),
      ),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: context.tr('Nombre de la carpeta'),
            hintText: context.tr('Navidad, Santa Cena…'),
          ),
          validator: (v) => (v ?? '').trim().isEmpty
              ? context.tr('Escribe un nombre')
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(context.tr('Cancelar')),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.of(dialog).pop(controller.text.trim());
            }
          },
          child: Text(context.tr('Guardar')),
        ),
      ],
    ),
  ).whenComplete(controller.dispose);
}
