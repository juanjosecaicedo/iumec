import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Cut, copy and paste for the selected text, at the end of the format bar,
/// in place of the system menu.
class ChatClipboardTools extends StatelessWidget {
  final TextEditingController controller;

  const ChatClipboardTools({super.key, required this.controller});

  Future<void> _copy({required bool cut}) async {
    final value = controller.value;
    await Clipboard.setData(ClipboardData(text: value.selection.textInside(value.text)));
    if (cut) _replace(value, '');
  }

  Future<void> _paste() async {
    final value = controller.value;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.isNotEmpty) _replace(value, text);
  }

  void _replace(TextEditingValue value, String text) {
    final sel = value.selection;
    controller.value = TextEditingValue(
      text: value.text.replaceRange(sel.start, sel.end, text),
      selection: TextSelection.collapsed(offset: sel.start + text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 1, height: 24, margin: const EdgeInsets.symmetric(horizontal: 4), color: cs.outlineVariant),
      _tool(context, Icons.content_cut, 'Cortar', () => _copy(cut: true)),
      _tool(context, Icons.content_copy, 'Copiar', () => _copy(cut: false)),
      _tool(context, Icons.content_paste, 'Pegar', _paste),
    ]);
  }

  Widget _tool(BuildContext context, IconData icon, String label, VoidCallback onTap) => IconButton(
    tooltip: context.tr(label),
    onPressed: onTap,
    style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
    icon: Icon(icon, size: 20),
  );
}
