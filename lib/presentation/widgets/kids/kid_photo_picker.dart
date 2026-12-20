import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

final _picker = ImagePicker();

/// Lets the parent take a photo or choose one; returns the local file path.
Future<String?> pickKidPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useSafeArea: true,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(sheet.tr('Tomar foto')),
          onTap: () => Navigator.pop(sheet, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(sheet.tr('Elegir de la galería')),
          onTap: () => Navigator.pop(sheet, ImageSource.gallery),
        ),
      ],
    ),
  );
  if (source == null) return null;
  final file = await _picker.pickImage(source: source, maxWidth: 1200, imageQuality: 85);
  return file?.path;
}
