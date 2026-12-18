import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../core/utils/emoji_text.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/worship_upload.dart';
import '../../../providers/emoji_picker_provider.dart';
import 'emoji/chat_emoji_composer_parts.dart';
import 'worship_chat_input_row.dart';
import 'worship_chat_pending_files.dart';

class WorshipChatComposer extends StatefulWidget {
  final void Function(String text, List<WorshipUpload> files) onSend;
  final EmojiPickerProvider? emojiPicker;
  const WorshipChatComposer({super.key, required this.onSend, this.emojiPicker});

  @override
  State<WorshipChatComposer> createState() => _WorshipChatComposerState();
}

class _WorshipChatComposerState extends State<WorshipChatComposer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _tapGroup = Object();
  List<WorshipUpload> _files = [];
  bool _emojiOpen = false;
  EmojiPickerProvider? _picker;

  EmojiPickerProvider get _emojis =>
      _picker ??= widget.emojiPicker ?? (sl<EmojiPickerProvider>()..load());

  @override
  void dispose() {
    if (widget.emojiPicker == null) _picker?.dispose();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(List<WorshipUpload> picked) => setState(
    () => _files = [..._files, ...picked].take(chatMaxFiles).toList(),
  );

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty && _files.isEmpty) return;
    final files = _files;
    _controller.clear();
    setState(() => _files = []);
    widget.onSend(text, files);
  }

  /// On a phone the picker takes the keyboard's place, and the other way round.
  void _toggleEmojis(bool compact) {
    final open = !_emojiOpen;
    setState(() => _emojiOpen = open);
    if (compact) open ? _focus.unfocus() : _focus.requestFocus();
  }

  void _write(String char, bool compact) {
    insertAtCursor(_controller, char);
    if (!compact) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final compact = box.maxWidth < LuminaFaithDesignSystem.compactBreakpoint;
    final parts = ChatEmojiComposerParts(
      open: _emojiOpen,
      compact: compact,
      tapGroup: _tapGroup,
      picker: () => _emojis,
      onToggle: () => _toggleEmojis(compact),
      onClose: () => setState(() => _emojiOpen = false),
      onEmoji: (c) => _write(c, compact),
      onBackspace: () => deleteBeforeCursor(_controller),
    );
    return parts.frame(context, [
      if (_files.isNotEmpty)
        WorshipChatPendingFiles(
          files: _files,
          onRemove: (i) => setState(() => _files = [..._files]..removeAt(i)),
        ),
      WorshipChatInputRow(
        controller: _controller,
        focusNode: _focus,
        fileCount: _files.length,
        onPicked: _add,
        onSubmit: _submit,
        onFieldTap: () {
          if (_emojiOpen && compact) setState(() => _emojiOpen = false);
        },
        emojiButton: parts.button(),
      ),
    ]);
  });
}
