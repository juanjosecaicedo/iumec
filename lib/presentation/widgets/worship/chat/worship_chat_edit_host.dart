import 'package:material_ui/material_ui.dart';
import 'emoji/chat_emoji_host.dart';
import 'worship_chat_composer.dart';

/// Edit mode of the message bar, as in WhatsApp: the message's text goes into
/// the field with the cursor at the end, and sending saves it instead.
mixin ChatEditHost
    on State<WorshipChatComposer>, ChatEmojiHost<WorshipChatComposer> {
  bool get isEditing => widget.editing != null;

  @override
  void didUpdateWidget(WorshipChatComposer old) {
    super.didUpdateWidget(old);
    final message = widget.editing;
    if (message != null && message.id != old.editing?.id) {
      emojiController.value = TextEditingValue(
        text: message.body,
        selection: TextSelection.collapsed(offset: message.body.length),
      );
      emojiFocus.requestFocus();
    } else if (message == null && old.editing != null) {
      emojiController.clear();
    } else if (widget.banner != null && old.banner == null) {
      emojiFocus.requestFocus(); // answering: straight to the keyboard
    }
  }

  /// Saves the edit if there is one; true when it did.
  bool submitEdit() {
    if (!isEditing) return false;
    widget.onEdit?.call(emojiController.text);
    return true;
  }
}
