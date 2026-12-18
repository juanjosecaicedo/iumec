import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

class WorshipChatTextField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final Widget? suffix;

  const WorshipChatTextField({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.focusNode,
    this.onTap,
    this.suffix,
  });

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
      decoration: InputDecoration(
        hintText: context.tr('Escribe un mensaje'),
        counterText: '',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        suffixIcon: suffix == null
            ? null
            : Padding(padding: const EdgeInsets.only(right: 2), child: suffix),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
