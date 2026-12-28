import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_upload.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../../screens/chat/chat_poll_create_screen.dart';
import '../plan/plan_maybe_read.dart';
import 'attach/chat_attach_sheet.dart';

/// Opens the gallery, the camera or the documents and hands over the files;
/// inside a conversation, also a new poll.
class WorshipChatAttachButton extends StatelessWidget {
  final ValueChanged<List<WorshipUpload>> onPicked;
  final bool enabled;

  const WorshipChatAttachButton({
    super.key,
    required this.onPicked,
    this.enabled = true,
  });

  Future<void> _open(BuildContext context) async {
    final chat = maybeProvide<WorshipConversationProvider>(context);
    final source = await showChatAttachSheet(context, [
      (icon: Icons.photo_library_outlined, label: 'Fotos', value: ChatFileSource.gallery, highlight: false),
      if (canTakeChatPhoto)
        (icon: Icons.photo_camera_outlined, label: 'Cámara', value: ChatFileSource.camera, highlight: false),
      (icon: Icons.description_outlined, label: 'Documento', value: ChatFileSource.documents, highlight: false),
      if (chat != null) (icon: Icons.bar_chart, label: 'Encuesta', value: _poll, highlight: true),
    ]);
    if (source == null || !context.mounted) return;
    if (source == _poll && chat != null) return _sendPoll(context, chat);
    final picked = await pickChatFiles(source as ChatFileSource);
    if (!context.mounted) return;
    if (picked.skipped.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context
                .tr('No se pudo adjuntar: {names}. Máximo 4 MB, sin videos.')
                .replaceAll('{names}', picked.skipped.join(', ')),
          ),
        ),
      );
    }
    if (picked.files.isNotEmpty) onPicked(picked.files);
  }

  static const _poll = 'poll';

  Future<void> _sendPoll(BuildContext context, WorshipConversationProvider chat) async {
    final draft = await openChatPollCreate(context);
    if (draft == null) return;
    final error = await chat.createPoll(draft.question, draft.options, draft.allowsMultiple);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(error))));
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Adjuntar'),
    onPressed: enabled ? () => _open(context) : null,
    style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
    icon: const Icon(Icons.attach_file),
  );
}
