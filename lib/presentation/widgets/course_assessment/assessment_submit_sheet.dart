import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Last check before sending: how many were answered and which are blank.
/// Returns true to send, or the number of a question to go back to.
Future<Object?> showAssessmentSubmitSheet(
  BuildContext context, {
  required int answered,
  required int total,
  required List<int> unanswered,
}) =>
    showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final cs = Theme.of(sheetContext).colorScheme;
        final summary = context.tr('Respondiste {n} de {total} preguntas.')
            .replaceAll('{n}', '$answered')
            .replaceAll('{total}', '$total');
        return SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('¿Enviar evaluación?'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(summary, style: const TextStyle(fontSize: 15)),
              if (unanswered.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(context.tr('Sin responder (cuentan como incorrectas):'), style: TextStyle(color: cs.onSurfaceVariant)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in unanswered)
                      ActionChip(label: Text('$n'), onPressed: () => Navigator.pop(sheetContext, n)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(context.tr('Después de enviarla no podrás cambiar tus respuestas.'), style: TextStyle(color: cs.onSurfaceVariant)),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: () => Navigator.pop(sheetContext, true),
                child: Text(context.tr('Enviar evaluación')),
              ),
              TextButton(onPressed: () => Navigator.pop(sheetContext), child: Text(context.tr('Seguir revisando'))),
            ],
          ),
        );
      },
    );
