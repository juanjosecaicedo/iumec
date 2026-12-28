import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chat_file_picker.dart';
import '../../../../domain/entities/worship_upload.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../../screens/chat/chat_poll_create_screen.dart';
import '../plan/plan_maybe_read.dart';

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
    final source = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _option(sheet, Icons.photo_library_outlined, 'Fotos', ChatFileSource.gallery),
            if (canTakeChatPhoto)
              _option(sheet, Icons.photo_camera_outlined, 'Cámara', ChatFileSource.camera),
            _option(sheet, Icons.description_outlined, 'Documento', ChatFileSource.documents),
            if (chat != null) _option(sheet, Icons.bar_chart, 'Encuesta', _poll),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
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

  Widget _option(
    BuildContext sheet,
    IconData icon,
    String label,
    Object source,
  ) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon),
    title: Text(sheet.tr(label)),
    onTap: () => Navigator.of(sheet).pop(source),
  );

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Adjuntar'),
    onPressed: enabled ? () => _open(context) : null,
    style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
    icon: const Icon(Icons.attach_file),
  );
}
