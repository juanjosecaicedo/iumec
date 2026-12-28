import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/chat_format_edit.dart';
import 'chat_clipboard_tools.dart';

/// Over the message box while text is selected: bold, italic, strikethrough,
/// code, lists and quote, then cut, copy and paste. A tool already on the
/// selection shows as active.
class ChatFormatBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Under the box (on the web), leaving room for the selection handles.
  final bool below;

  const ChatFormatBar({super.key, required this.controller, required this.focusNode, this.below = false});

  static const _tools = [
    (ChatFormatTool.bold, 'B', 'Negrita', TextStyle(fontWeight: FontWeight.w800)),
    (ChatFormatTool.italic, 'I', 'Cursiva', TextStyle(fontStyle: FontStyle.italic, fontFamily: 'serif', fontSize: 17)),
    (ChatFormatTool.strike, 'S', 'Tachado', TextStyle(decoration: TextDecoration.lineThrough)),
    (ChatFormatTool.code, '</>', 'Código', TextStyle(fontFamily: 'monospace', fontSize: 13)),
    (ChatFormatTool.bullet, '•≡', 'Lista con viñetas', TextStyle(fontSize: 16)),
    (ChatFormatTool.number, '1.', 'Lista numerada', TextStyle(fontWeight: FontWeight.w600)),
    (ChatFormatTool.quote, '❝', 'Cita', TextStyle(fontSize: 18)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final sel = controller.selection;
        final show = focusNode.hasFocus && sel.isValid && !sel.isCollapsed;
        // Part of the field: a click on a tool does not take the focus away.
        return TextFieldTapRegion(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 150),
            child: show ? _bar(context) : const SizedBox(width: double.infinity),
          ),
        );
      },
    );
  }

  Widget _bar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: below ? const EdgeInsets.fromLTRB(12, 18, 12, 6) : const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Semantics(
        container: true,
        label: context.tr('Formato del texto'),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final (tool, glyph, label, look) in _tools)
              _button(context, cs, tool, glyph, label, look),
            // On the web the browser's menu already cuts, copies and pastes.
            if (!kIsWeb) ChatClipboardTools(controller: controller),
          ]),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, ColorScheme cs, ChatFormatTool tool, String glyph, String label, TextStyle look) {
    final on = chatFormatActive(controller.value, tool);
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tooltip(
        message: context.tr(label),
        child: Semantics(
          button: true,
          toggled: on,
          label: context.tr(label),
          excludeSemantics: true,
          child: Material(
            color: on ? cs.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              // Keeps the keyboard and the selection while the tool is tapped.
              canRequestFocus: false,
              onTap: () => controller.value = applyChatFormat(controller.value, tool),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Center(
                  child: Text(glyph, style: look.copyWith(color: on ? cs.primary : cs.onSurface)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
