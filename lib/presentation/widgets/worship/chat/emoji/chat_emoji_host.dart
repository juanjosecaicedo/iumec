import 'package:material_ui/material_ui.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/utils/emoji_text.dart';
import '../../../../providers/emoji_picker_provider.dart';
import '../worship_chat_scope.dart';
import 'chat_emoji_composer_parts.dart';

/// The emoji picker's state for a message bar that owns [emojiController] and
/// [emojiFocus]. The picker is made on first use and disposed with the bar.
mixin ChatEmojiHost<T extends StatefulWidget> on State<T> {
  TextEditingController get emojiController;
  FocusNode get emojiFocus;
  EmojiPickerProvider? get injectedEmojiPicker;

  final _tapGroup = Object();
  bool emojiOpen = false;
  EmojiPickerProvider? _picker;

  EmojiPickerProvider get _emojis =>
      _picker ??= injectedEmojiPicker ?? (sl<EmojiPickerProvider>()..load());

  void disposeEmojis() {
    if (injectedEmojiPicker == null) _picker?.dispose();
  }

  /// On a phone the picker takes the keyboard's place, and the other way round.
  void _toggle(bool compact) {
    setState(() => emojiOpen = !emojiOpen);
    if (compact) emojiOpen ? emojiFocus.unfocus() : emojiFocus.requestFocus();
  }

  /// A tap in the field brings the keyboard back on a phone.
  void closeEmojisOnFieldTap(bool compact) {
    if (emojiOpen && compact) setState(() => emojiOpen = false);
  }

  ChatEmojiComposerParts emojiParts(bool compact) => ChatEmojiComposerParts(
    open: emojiOpen,
    compact: compact,
    tapGroup: _tapGroup,
    picker: () => _emojis,
    onToggle: () => _toggle(compact),
    onClose: () => setState(() => emojiOpen = false),
    onEmoji: (c) {
      insertAtCursor(emojiController, c);
      if (!compact) emojiFocus.requestFocus();
    },
    onBackspace: () => deleteBeforeCursor(emojiController),
    onSticker: WorshipChatScope.maybeOf(context)?.onSticker,
  );
}
