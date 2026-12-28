import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// The rounded text field, with the button to post inside it once there is
/// something to post. Null [onSend] while one is sent.
class NewsCommentInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focus;
  final bool replying;
  final VoidCallback? onSend;

  const NewsCommentInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.focus,
    this.replying = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outline),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              minLines: 1,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              style: LuminaFaithDesignSystem.interText(16, height: 1.4),
              decoration: InputDecoration(
                hintText: context.tr(replying ? 'Escribe tu respuesta' : 'Escribe un comentario'),
                hintStyle: LuminaFaithDesignSystem.interText(16, height: 1.4, color: cs.onSurfaceVariant),
                counterText: '',
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => controller.text.trim().isEmpty
                ? const SizedBox(height: 46)
                // The main action's colors: the theme paints every icon button in ink.
                : IconButton(
                    tooltip: context.tr('Publicar'),
                    onPressed: onSend,
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      backgroundColor: cs.primaryContainer,
                      foregroundColor: cs.primary,
                      disabledBackgroundColor: cs.surfaceContainer,
                      disabledForegroundColor: cs.onSurfaceVariant,
                      fixedSize: const Size(48, 36),
                      minimumSize: const Size(48, 36),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                  ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
