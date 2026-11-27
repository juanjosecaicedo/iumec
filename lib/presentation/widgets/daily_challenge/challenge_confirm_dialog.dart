import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';

/// Asks once more before sending: each question allows a single attempt.
Future<bool> confirmChallengeAnswer(
  BuildContext context, {
  required DailyChallengeOption option,
  required bool isPractice,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('¿Confirmas tu respuesta?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${option.letter} · ${option.text}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            isPractice
                ? context.tr('Es práctica: no suma puntos ni racha.')
                : context.tr('Solo tienes un intento para esta pregunta.'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(context.tr('Cambiar')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(context.tr('Sí, enviar')),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
