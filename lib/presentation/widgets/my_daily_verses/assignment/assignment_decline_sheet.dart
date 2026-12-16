import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_verse_assignment_provider.dart';

/// Asks for an optional reason before declining, as the web does.
Future<void> showAssignmentDeclineSheet(BuildContext context) {
  final provider = context.read<DailyVerseAssignmentProvider>();
  final reason = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(sheet).bottom),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('¿No puedes participar?'), style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              context.tr('Avisaremos al equipo para reasignar la fecha. Puedes contarles el motivo.'),
              style: TextStyle(color: Theme.of(sheet).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reason,
              maxLength: 1000,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(labelText: context.tr('Motivo (opcional)')),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Theme.of(sheet).colorScheme.error,
                foregroundColor: Theme.of(sheet).colorScheme.onError,
              ),
              onPressed: () {
                Navigator.of(sheet).pop();
                provider.respond('reject', reason: reason.text);
              },
              child: Text(context.tr('Confirmar que no puedo')),
            ),
          ],
        ),
      ),
    ),
  ).whenComplete(reason.dispose);
}
