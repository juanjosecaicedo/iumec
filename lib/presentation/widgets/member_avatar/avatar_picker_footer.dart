import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "Quitar" (when there is a picture to take off) and the main button.
class AvatarPickerFooter extends StatelessWidget {
  final String confirmLabel;
  final bool saving;
  final VoidCallback? onConfirm;
  final VoidCallback? onRemove;

  const AvatarPickerFooter({
    super.key,
    required this.confirmLabel,
    required this.saving,
    this.onConfirm,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        if (onRemove != null) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: cs.error, minimumSize: const Size(0, 48)),
            onPressed: saving ? null : onRemove,
            child: Text(context.tr('Quitar')),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: saving ? null : onConfirm,
            child: saving
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(confirmLabel),
          ),
        ),
      ],
    );
  }
}
