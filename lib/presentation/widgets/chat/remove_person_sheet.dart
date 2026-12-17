import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Asks before taking [name] out of the team.
Future<bool> confirmRemovePerson(BuildContext context, String name) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) {
      final theme = Theme.of(sheet);
      final cs = theme.colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheet
                    .tr('¿Quitar a {name} del equipo?')
                    .replaceAll('{name}', name),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                sheet.tr(
                  'Dejará de ver este canal de inmediato. Los mensajes que ya envió se conservan.',
                ),
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.errorContainer,
                  foregroundColor: cs.onErrorContainer,
                ),
                onPressed: () => Navigator.of(sheet).pop(true),
                child: Text(sheet.tr('Quitar del equipo')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(sheet).pop(false),
                child: Text(sheet.tr('Cancelar')),
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok ?? false;
}
