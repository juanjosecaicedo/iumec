import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';

final _picker = ImagePicker();

bool get canTakeAvatarPhoto => _picker.supportsImageSource(ImageSource.camera);

/// Opens the camera or the gallery and reads the photo into memory, already
/// reduced to a size that looks sharp as an avatar.
Future<AvatarPhoto?> pickAvatarPhoto(ImageSource source) async {
  final file = await _picker.pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 85,
    preferredCameraDevice: CameraDevice.front,
  );
  if (file == null) return null;
  final name = file.name.contains('.') ? file.name : '${file.name}.jpg';
  return AvatarPhoto(bytes: await file.readAsBytes(), name: name);
}

/// [pickAvatarPhoto], telling the member when the camera or gallery fails.
Future<AvatarPhoto?> pickAvatarPhotoOrWarn(BuildContext context, ImageSource source) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.tr('No pudimos abrir la foto. Revisa el permiso de la cámara e inténtalo de nuevo.');
  try {
    return await pickAvatarPhoto(source);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
    return null;
  }
}
