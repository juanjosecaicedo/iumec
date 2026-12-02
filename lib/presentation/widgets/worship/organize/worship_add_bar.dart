import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Fixed bottom button with a top border ("Agregar organizador").
class WorshipAddBar extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const WorshipAddBar({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primaryContainer,
                foregroundColor: cs.onPrimaryContainer,
              ),
              onPressed: onPressed,
              icon: const Icon(Icons.add),
              label: Text(context.tr(label)),
            ),
          ),
        ),
      ),
    );
  }
}
