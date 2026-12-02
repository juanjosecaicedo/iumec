import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Elegir otra" or "Programar igual" after a conflict.
class WorshipConflictActions extends StatelessWidget {
  final VoidCallback onOther;
  final VoidCallback onForce;
  const WorshipConflictActions({
    super.key,
    required this.onOther,
    required this.onForce,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onOther,
              child: Text(context.tr('Elegir otra')),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.onErrorContainer,
              ),
              onPressed: onForce,
              child: Text(context.tr('Programar igual')),
            ),
          ),
        ),
      ],
    );
  }
}
