import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';

/// Round send button: green (active) when there is text, gray otherwise.
class CommentSendButton extends StatelessWidget {
  final bool enabled;
  final bool sending;
  final VoidCallback onPressed;

  const CommentSendButton({
    super.key,
    required this.enabled,
    required this.sending,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: context.tr('Enviar'),
      style: IconButton.styleFrom(
        backgroundColor: cs.primaryContainer,
        disabledBackgroundColor: cs.surfaceContainer,
      ),
      onPressed: enabled && !sending ? onPressed : null,
      icon: sending
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(LucideIcons.send, size: 20, color: enabled ? cs.primary : cs.onSurfaceVariant),
    );
  }
}
