import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../../domain/entities/worship_upload.dart';
import 'format/chat_format_bar.dart';
import 'format/chat_format_controller.dart';
import 'mention/chat_mention_picker.dart';
import 'worship_chat_attach_button.dart';
import 'worship_chat_text_field.dart';

/// Attach button, message field (with the emoji button inside) and send button.
class WorshipChatInputRow extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final int fileCount;
  final ValueChanged<List<WorshipUpload>> onPicked;
  final VoidCallback onSubmit;
  final VoidCallback onFieldTap;
  final Widget emojiButton;

  /// While a message is edited: no files, and a check to save.
  final WorshipChatMessage? editing;

  /// Over the field: the message being answered or edited.
  final Widget? banner;

  const WorshipChatInputRow({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.fileCount,
    required this.onPicked,
    required this.onSubmit,
    required this.onFieldTap,
    required this.emojiButton,
    this.editing,
    this.banner,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final edit = editing;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
      child: Row(
        children: [
          WorshipChatAttachButton(
            onPicked: onPicked,
            enabled: edit == null && fileCount < chatMaxFiles,
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                WorshipChatTextField(
                  controller: controller,
                  focusNode: focusNode,
                  onSubmit: onSubmit,
                  onTap: onFieldTap,
                  endPadding: 50,
                ),
                Padding(padding: const EdgeInsets.all(2), child: emojiButton),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: context.tr(edit == null ? 'Enviar' : 'Guardar'),
            onPressed: onSubmit,
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              backgroundColor: cs.primaryContainer,
              foregroundColor: cs.onPrimaryContainer,
            ),
            icon: Icon(edit == null ? Icons.send_outlined : Icons.check),
          ),
        ],
      ),
    );
    // On the web the browser draws its own menu over the selection, which
    // the app cannot hide: there the bar goes under the box, out of its way.
    final bar = ChatFormatBar(controller: controller, focusNode: focusNode, below: kIsWeb);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (banner case final top?) top,
      if (controller case final ChatFormatController c) ChatMentionPicker(controller: c, focusNode: focusNode),
      if (!kIsWeb) bar,
      row,
      if (kIsWeb) bar,
    ]);
  }
}
