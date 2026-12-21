import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../../domain/entities/member_avatar.dart';
import '../widgets/member_avatar/avatar_photo_picking.dart';
import '../widgets/member_avatar/crop/avatar_crop_area.dart';
import '../widgets/member_avatar/crop/avatar_crop_controller.dart';
import '../widgets/member_avatar/crop/avatar_crop_controls.dart';

/// "Ajustar foto": the member frames the photo; returns a square 512 px PNG.
class AvatarCropScreen extends StatefulWidget {
  final AvatarPhoto photo;
  const AvatarCropScreen({super.key, required this.photo});

  static Future<AvatarPhoto?> open(BuildContext context, AvatarPhoto photo) => Navigator.of(context)
      .push<AvatarPhoto>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => AvatarCropScreen(photo: photo)));

  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  late final _crop = AvatarCropController(widget.photo);
  bool _saving = false;

  @override
  void dispose() {
    _crop.dispose();
    super.dispose();
  }

  Future<void> _otherPhoto() async {
    final photo = await pickAvatarPhotoOrWarn(context, ImageSource.gallery);
    if (photo != null) await _crop.replace(photo);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final photo = await _crop.capture();
    if (mounted) Navigator.of(context).pop(photo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: 104,
        leading: TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('Cancelar')),
        ),
        title: Text(context.tr('Ajustar foto')),
        actions: [
          ListenableBuilder(
            listenable: _crop,
            builder: (_, _) => TextButton(onPressed: _crop.ready && !_saving ? _save : null, child: Text(context.tr('Guardar'))),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _crop,
          builder: (context, _) => Column(
            children: [
              Expanded(
                child: AvatarCropArea(
                  bytes: _crop.photo.bytes,
                  imageSize: _crop.imageSize,
                  turns: _crop.turns,
                  controller: _crop.transform,
                  boundaryKey: _crop.boundaryKey,
                  onSide: _crop.setSide,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: AvatarCropControls(zoom: _crop.zoom, onZoom: _crop.zoomTo, onRotate: _crop.rotate, onOtherPhoto: _otherPhoto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
