import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/chat_mention.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../../domain/entities/worship_upload.dart';
import '../../../providers/emoji_picker_provider.dart';
import 'emoji/chat_emoji_host.dart';
import 'format/chat_format_controller.dart';
import 'worship_chat_edit_host.dart';
import 'worship_chat_input_row.dart';
import 'worship_chat_pending_files.dart';

class WorshipChatComposer extends StatefulWidget {
  /// The text, its files and the people mentioned with @ in it.
  final void Function(String text, List<WorshipUpload> files, List<ChatMention> mentions) onSend;
  final EmojiPickerProvider? emojiPicker;
  /// Every change of the text, typed or not; used to tell others one writes.
  final ValueChanged<String>? onTextChanged;
  final WorshipChatMessage? editing; // sending then calls [onEdit]
  final void Function(String text, List<ChatMention> mentions)? onEdit;
  final Widget? banner; // what is being answered or edited

  const WorshipChatComposer({
    super.key,
    required this.onSend,
    this.emojiPicker,
    this.onTextChanged,
    this.editing,
    this.onEdit,
    this.banner,
  });

  @override
  State<WorshipChatComposer> createState() => _WorshipChatComposerState();
}

class _WorshipChatComposerState extends State<WorshipChatComposer>
    with ChatEmojiHost, ChatEditHost {
  final _controller = ChatFormatController();
  final _focus = FocusNode();
  List<WorshipUpload> _files = [];
  @override
  TextEditingController get emojiController => _controller;
  @override
  FocusNode get emojiFocus => _focus;
  @override
  EmojiPickerProvider? get injectedEmojiPicker => widget.emojiPicker;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => widget.onTextChanged?.call(_controller.text));
  }

  @override
  void dispose() {
    disposeEmojis();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(List<WorshipUpload> picked) => setState(() => _files = [..._files, ...picked].take(chatMaxFiles).toList());

  void _submit() {
    if (submitEdit()) return;
    final text = _controller.text.trim();
    if (text.isEmpty && _files.isEmpty) return;
    final (files, mentions) = (_files, _controller.takeMentions());
    _controller.clear();
    setState(() => _files = []);
    widget.onSend(text, files, mentions);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final compact = box.maxWidth < LuminaFaithDesignSystem.compactBreakpoint;
    final parts = emojiParts(compact);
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
        onFieldTap: () => closeEmojisOnFieldTap(compact),
        editing: widget.editing,
        banner: widget.banner,
        emojiButton: parts.button(),
      ),
    ]);
  });
}
