import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_upload.dart';

/// How many songs were imported and which files were not.
Future<void> showSongImportResultDialog(
  BuildContext context, {
  WorshipSongImportResult? result,
  List<String> skipped = const [],
}) {
  final cs = Theme.of(context).colorScheme;
  final unreadable = [...?result?.invalid, ...skipped];
  final pdfMissing =
      result?.pdfSupported == false &&
      unreadable.any((n) => n.toLowerCase().endsWith('.pdf'));
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(
        '${result?.imported ?? 0} ${context.tr('canciones importadas')}',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Revisa las canciones importadas antes de usarlas.')),
          if (unreadable.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              context.tr('No se pudieron leer:'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final n in unreadable)
              Text('• $n', style: TextStyle(color: cs.error)),
          ],
          if (pdfMissing) ...[
            const SizedBox(height: 12),
            Text(
              context.tr(
                'El servidor todavía no lee PDF. Exporta la canción como texto.',
              ),
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(context.tr('Entendido')),
        ),
      ],
    ),
  );
}
