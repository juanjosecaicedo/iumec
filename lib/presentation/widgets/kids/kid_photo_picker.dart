import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';

final _picker = ImagePicker();

/// Lets the parent take a photo or choose one. The photo is read into memory
/// right away, as the chat does, so it shows and uploads without the temp file.
Future<KidPhoto?> pickKidPhoto(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.tr('No pudimos abrir la foto. Revisa el permiso de la cámara e inténtalo de nuevo.');
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useSafeArea: true,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_picker.supportsImageSource(ImageSource.camera))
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
  try {
    final file = await _picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1200, imageQuality: 85);
    return file == null ? null : _read(file);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
    return null;
  }
}

/// On Android the system may close the app while the camera is open; this
/// returns the photo taken then, if any.
Future<KidPhoto?> recoverKidPhoto() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  final lost = await _picker.retrieveLostData();
  final file = lost.file;
  return file == null ? null : _read(file);
}

Future<KidPhoto> _read(XFile file) async {
  final name = file.name.contains('.') ? file.name : '${file.name}.jpg';
  return KidPhoto(bytes: await file.readAsBytes(), name: name);
}
