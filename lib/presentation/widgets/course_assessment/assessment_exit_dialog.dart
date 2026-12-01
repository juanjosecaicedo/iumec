import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Leaving keeps the attempt open (and its clock running) but the options
/// marked on this screen are not saved, so the member confirms first.
Future<bool> confirmAssessmentExit(BuildContext context) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('¿Salir de la evaluación?')),
      content: Text(context.tr(
        'Las respuestas que marcaste se perderán. Si la evaluación tiene tiempo, el reloj sigue corriendo.',
      )),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.tr('Salir'))),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Seguir respondiendo'))),
      ],
    ),
  );
  return leave ?? false;
}
