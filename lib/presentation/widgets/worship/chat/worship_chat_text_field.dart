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

  /// Height of the format bar, which shows over the box while text is selected.
  static const _formatBar = 56.0;

  /// The system menu (cut, copy, paste…), lifted over the format bar while
  /// text is selected so it does not cover it.
  Widget _menu(BuildContext context, EditableTextState state) {
    final anchors = state.contextMenuAnchors;
    final lift = Offset(0, controller.selection.isCollapsed ? 0 : -_formatBar);
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: TextSelectionToolbarAnchors(
        primaryAnchor: anchors.primaryAnchor + lift,
        secondaryAnchor: anchors.secondaryAnchor == null ? null : anchors.secondaryAnchor! + lift,
      ),
      buttonItems: state.contextMenuButtonItems,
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
