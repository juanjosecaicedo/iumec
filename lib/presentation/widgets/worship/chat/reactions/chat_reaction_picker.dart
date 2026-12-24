import 'package:material_ui/material_ui.dart';
import '../../../../../core/di/injection.dart';
import '../../../../providers/emoji_picker_provider.dart';
import '../emoji/chat_emoji_panel.dart';

/// «+»: any emoji, with the same picker as the message bar. Returns it.
Future<String?> pickChatReaction(BuildContext context, {EmojiPickerProvider? picker}) async {
  final emojis = picker ?? (sl<EmojiPickerProvider>()..load());
  try {
    return await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SizedBox(
          height: (MediaQuery.sizeOf(sheet).height * 0.55).clamp(320.0, 480.0),
          child: ChatEmojiPanel(
            picker: emojis,
            onEmoji: (e) => Navigator.of(sheet).pop(e),
            onBackspace: () {},
          ),
        ),
      ),
    );
  } finally {
    if (picker == null) emojis.dispose();
  }
}
