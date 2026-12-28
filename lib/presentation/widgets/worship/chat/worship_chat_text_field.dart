import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The message box. Selecting text offers bold, italic, strikethrough and
/// monospace, which add WhatsApp's markers around it.
class WorshipChatTextField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final double endPadding;

  const WorshipChatTextField({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.focusNode,
    this.onTap,
    this.endPadding = 16,
  });

  /// WhatsApp formatting the selected text can take.
  static const _marks = [('Negrita', '*'), ('Cursiva', '_'), ('Tachado', '~'), ('Monoespaciado', '```')];

  /// Puts [mark] around the selection, as WhatsApp does from its menu.
  void _wrap(String mark) {
    final text = controller.text;
    final sel = controller.selection;
    final picked = sel.textInside(text);
    controller.value = TextEditingValue(
      text: '${sel.textBefore(text)}$mark$picked$mark${sel.textAfter(text)}',
      selection: TextSelection.collapsed(offset: sel.end + mark.length * 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onTap: onTap,
      minLines: 1,
      maxLines: 4,
      maxLength: 5000,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => onSubmit(),
      contextMenuBuilder: (context, state) => AdaptiveTextSelectionToolbar.buttonItems(
        anchors: state.contextMenuAnchors,
        buttonItems: [
          ...state.contextMenuButtonItems,
          if (controller.selection.isValid && !controller.selection.isCollapsed)
            for (final (label, mark) in _marks)
              ContextMenuButtonItem(
                label: context.tr(label),
                onPressed: () {
                  _wrap(mark);
                  state.hideToolbar();
                },
              ),
        ],
      ),
      decoration: InputDecoration(
        hintText: context.tr('Escribe un mensaje'),
        counterText: '',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainer,
        contentPadding: EdgeInsets.fromLTRB(16, 12, endPadding, 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
