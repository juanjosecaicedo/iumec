import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../member_avatar/avatar_photo_picking.dart';

/// What the leader does with the group's photo.
enum ChatGroupPhotoChoice { camera, gallery, remove }

extension ChatGroupPhotoSource on ChatGroupPhotoChoice {
  ImageSource get source =>
      this == ChatGroupPhotoChoice.camera ? ImageSource.camera : ImageSource.gallery;
}

/// "Foto del grupo": take one, choose one or remove the one it has.
Future<ChatGroupPhotoChoice?> askChatGroupPhoto(
  BuildContext context, {
  required bool hasPhoto,
}) => showModalBottomSheet<ChatGroupPhotoChoice>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final cs = Theme.of(context).colorScheme;
    Widget option(ChatGroupPhotoChoice c, IconData icon, String label, {Color? color}) =>
        ListTile(
          minTileHeight: 52,
          leading: Icon(icon, color: color),
          title: Text(context.tr(label), style: TextStyle(color: color)),
          onTap: () => Navigator.of(context).pop(c),
        );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              context.tr('Foto del grupo'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (canTakeAvatarPhoto)
            option(ChatGroupPhotoChoice.camera, Icons.photo_camera_outlined, 'Tomar foto'),
          option(ChatGroupPhotoChoice.gallery, Icons.photo_library_outlined, 'Elegir de la galería'),
          if (hasPhoto)
            option(
              ChatGroupPhotoChoice.remove,
              Icons.delete_outline,
              'Quitar foto',
              color: cs.error,
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  },
);
