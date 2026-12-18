import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Search box at the top of the emoji picker.
class ChatEmojiSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const ChatEmojiSearchField({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.tr('Buscar emoji'),
          prefixIcon: const Icon(Icons.search, size: 20),
          filled: true,
          fillColor: cs.surfaceContainer,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
