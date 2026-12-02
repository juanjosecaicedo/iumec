import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Cancel and the destructive "Rechazar servicio" button.
class DeclineButtons extends StatelessWidget {
  final VoidCallback onConfirm;
  const DeclineButtons({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Cancelar')),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.errorContainer,
              foregroundColor: cs.onErrorContainer,
            ),
            onPressed: onConfirm,
            child: Text(context.tr('Rechazar servicio')),
          ),
        ),
      ],
    );
  }
}
