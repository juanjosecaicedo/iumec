import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The message box. Selecting text shows the format bar above it.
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

  /// While text is selected, the format bar (with cut, copy and paste) takes
  /// the place of the system menu, the same on Android, iPhone and the web.
  Widget _menu(BuildContext context, EditableTextState state) {
    if (!controller.selection.isCollapsed) return const SizedBox.shrink();
    return AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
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
      contextMenuBuilder: _menu,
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
