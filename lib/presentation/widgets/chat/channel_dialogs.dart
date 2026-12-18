import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/usecases/rename_member_channel_usecase.dart';

/// Asks for a new name and saves it; returns it, or null if cancelled.
Future<String?> renameChannel(
  BuildContext context,
  int conversationId,
  String current,
) async {
  final controller = TextEditingController(text: current);
  final name = await showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(dialog.tr('Cambiar nombre')),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: dialog.tr('Nombre del canal')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(dialog.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(controller.text.trim()),
          child: Text(dialog.tr('Guardar')),
        ),
      ],
    ),
  );
  controller.dispose();
  if (name == null || name.length < 2 || name == current) return null;
  await sl<RenameMemberChannelUseCase>()(conversationId, name);
  return name;
}

/// Asks before deleting a channel or leaving it.
Future<bool> confirmChannelAction(
  BuildContext context, {
  required bool leaving,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(dialog.tr(leaving ? '¿Salir del canal?' : '¿Eliminar el canal?')),
      content: Text(
        dialog.tr(
          leaving
              ? 'Dejarás de ver sus mensajes. Para volver, alguien tendrá que agregarte.'
              : 'Se borrarán todos sus mensajes para todos. No se puede deshacer.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(dialog.tr('Cancelar')),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialog).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(dialog.tr(leaving ? 'Salir' : 'Eliminar')),
        ),
      ],
    ),
  );
  return ok ?? false;
}
