import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Asks once more before sending the words: each passage allows a single attempt.
Future<bool> confirmChallengePassage(BuildContext context, {required List<String> words, required bool isPractice}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('¿Comprobar el pasaje?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words.join(' · '), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(
            isPractice
                ? context.tr('Es práctica: no suma puntos ni racha.')
                : context.tr('Solo tienes un intento para esta pregunta.'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Cambiar'))),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.tr('Comprobar'))),
      ],
    ),
  );
  return confirmed ?? false;
}
