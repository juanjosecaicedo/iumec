import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Name (and address, for links) of a file. With [url] null only the name is
/// asked. Returns null when cancelled.
Future<({String name, String? url})?> showSongFileNameDialog(
  BuildContext context, {
  String name = '',
  String? url,
  bool newLink = false,
}) {
  final nameCtrl = TextEditingController(text: name);
  final urlCtrl = TextEditingController(text: url ?? '');
  final withUrl = newLink || url != null;
  final formKey = GlobalKey<FormState>();
  return showDialog<({String name, String? url})>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(context.tr(newLink ? 'Añadir enlace' : 'Renombrar')),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              autofocus: true,
              maxLength: 255,
              decoration: InputDecoration(labelText: context.tr('Nombre')),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? context.tr('Escribe un nombre')
                  : null,
            ),
            if (withUrl)
              TextFormField(
                controller: urlCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'URL'),
                validator: (v) =>
                    Uri.tryParse((v ?? '').trim())?.hasScheme == true
                    ? null
                    : context.tr('Escribe una dirección válida (https://…)'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(context.tr('Cancelar')),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.of(dialog).pop((
              name: nameCtrl.text.trim(),
              url: withUrl ? urlCtrl.text.trim() : null,
            ));
          },
          child: Text(context.tr('Guardar')),
        ),
      ],
    ),
  ).whenComplete(() {
    nameCtrl.dispose();
    urlCtrl.dispose();
  });
}
