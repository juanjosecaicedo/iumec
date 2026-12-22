import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "Quitar" (when there is a picture to take off) and the main button, fixed
/// under the scrolling content and kept above the phone's navigation bar.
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomSheetTheme.backgroundColor ?? cs.surfaceContainerLow,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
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
          ),
        ),
      ),
    );
  }
}
