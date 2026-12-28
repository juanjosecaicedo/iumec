import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_upload.dart';
import '../../../domain/usecases/change_chat_photo_usecase.dart';
import '../../screens/avatar_crop_screen.dart';
import '../member_avatar/avatar_photo_picking.dart';
import '../worship/chat/worship_chat_image_viewer.dart';
import '../worship/common/worship_avatar.dart';
import 'chat_group_photo_sheet.dart';
import 'chat_subject_icon.dart';

/// The group's photo, or its icon. Whoever manages it gets a camera button to
/// put, change or remove it; everybody may open it full screen.
class ChatGroupPhoto extends StatefulWidget {
  final int conversationId;
  final String name;
  final String? photoUrl;
  final bool canChange;
  final ValueChanged<String?>? onChanged;

  const ChatGroupPhoto({
    super.key,
    required this.conversationId,
    required this.name,
    required this.photoUrl,
    required this.canChange,
    this.onChanged,
  });

  @override
  State<ChatGroupPhoto> createState() => _ChatGroupPhotoState();
}

class _ChatGroupPhotoState extends State<ChatGroupPhoto> {
  late String? _url = widget.photoUrl;
  bool _saving = false;

  Future<void> _change() async {
    final messenger = ScaffoldMessenger.of(context);
    final choice = await askChatGroupPhoto(context, hasPhoto: _url != null);
    if (choice == null || !mounted) return;
    WorshipUpload? upload;
    if (choice != ChatGroupPhotoChoice.remove) {
      final picked = await pickAvatarPhotoOrWarn(context, choice.source);
      if (picked == null || !mounted) return;
      final framed = await AvatarCropScreen.open(context, picked);
      if (framed == null) return;
      upload = WorshipUpload(name: framed.name, bytes: framed.bytes);
    }
    setState(() => _saving = true);
    try {
      final url = await sl<ChangeChatPhotoUseCase>()(widget.conversationId, upload);
      if (!mounted) return;
      setState(() => _url = url);
      widget.onChanged?.call(url);
    } on Failure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(context.tr('No se pudo cambiar la foto.'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final url = _url;
    final photo = url == null
        ? const ChatSubjectIcon(Icons.groups_outlined, size: 60)
        : InkWell(
            customBorder: const CircleBorder(),
            onTap: () => openWorshipChatImage(context, url, widget.name),
            child: WorshipAvatar(widget.name, size: 60, avatarUrl: url, ring: true),
          );
    if (!widget.canChange) return photo;
    return Stack(clipBehavior: Clip.none, children: [
      photo,
      Positioned(
        right: -10,
        bottom: -10,
        child: IconButton.filled(
          tooltip: context.tr(url == null ? 'Agregar foto al grupo' : 'Cambiar la foto del grupo'),
          onPressed: _saving ? null : _change,
          style: IconButton.styleFrom(
            backgroundColor: cs.primaryContainer,
            foregroundColor: cs.primary,
            side: BorderSide(color: cs.surface, width: 3),
          ),
          icon: _saving
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.photo_camera_outlined, size: 20),
        ),
      ),
    ]);
  }
}
