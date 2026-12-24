import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// The text field and the round send button. Null [onSend] while one is sent.
class NewsCommentInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onSend;

  const NewsCommentInput({super.key, required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 5,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            style: LuminaFaithDesignSystem.interText(16),
            decoration: InputDecoration(
              hintText: context.tr('Escribe un comentario'),
              hintStyle: LuminaFaithDesignSystem.interText(16, color: cs.onSurfaceVariant),
              counterText: '',
            ),
          ),
        ),
        const SizedBox(width: 8),
        // The main action's colors: the theme paints every icon button in ink.
        IconButton(
          tooltip: context.tr('Enviar'),
          onPressed: onSend,
          style: IconButton.styleFrom(
            backgroundColor: cs.primaryContainer,
            foregroundColor: cs.primary,
            disabledBackgroundColor: cs.surfaceContainer,
            disabledForegroundColor: cs.onSurfaceVariant,
            fixedSize: const Size.square(48),
          ),
          icon: const Icon(Icons.send_rounded, size: 22),
        ),
      ],
    );
  }
}
