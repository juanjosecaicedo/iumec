import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

class WorshipChatTextField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;

  const WorshipChatTextField({
    super.key,
    required this.controller,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
