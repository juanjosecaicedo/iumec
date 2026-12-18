import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// The smiley in the message field. While the picker is open on a phone it
/// turns into a keyboard key that brings the keyboard back.
class ChatEmojiToggle extends StatelessWidget {
  final bool open;
  final bool showKeyboardIcon;
  final VoidCallback onPressed;

  const ChatEmojiToggle({
    super.key,
    required this.open,
    required this.showKeyboardIcon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final keyboard = open && showKeyboardIcon;
    return IconButton(
      tooltip: context.tr(keyboard ? 'Mostrar el teclado' : 'Emojis'),
      isSelected: open,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        backgroundColor: open ? cs.primaryContainer : null,
      ),
      color: open ? cs.primary : cs.onSurfaceVariant,
      icon: Icon(
        keyboard ? Icons.keyboard_outlined : Icons.emoji_emotions_outlined,
      ),
    );
  }
}
