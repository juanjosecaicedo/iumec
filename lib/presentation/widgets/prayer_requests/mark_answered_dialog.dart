import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

Future<String?> showMarkAnsweredDialog(BuildContext context) {
  final noteCtrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr('Marcar como respondida')),
      content: TextField(
        controller: noteCtrl,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: ctx.tr('Nota de gratitud (opcional)'),
          hintText: ctx.tr('Comparte cómo Dios respondió esta oración...'),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: Text(ctx.tr('Cancelar')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: LuminaFaithDesignSystem.primary,
          ),
          onPressed: () => Navigator.of(ctx).pop(noteCtrl.text.trim()),
          child: Text(ctx.tr('Confirmar')),
        ),
      ],
    ),
  );
}
