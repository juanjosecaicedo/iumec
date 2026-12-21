import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/avatar_crop_math.dart';
import '../../../../domain/entities/member_avatar.dart';

/// State of "Ajustar foto": the photo, its size, the turns and the framing.
class AvatarCropController extends ChangeNotifier {
  final transform = TransformationController();
  final boundaryKey = GlobalKey();
  AvatarPhoto photo;
  Size? imageSize;
  int turns = 0;
  double _side = 0;
  bool _disposed = false;

  AvatarCropController(this.photo) {
    transform.addListener(notifyListeners);
    _load();
  }

  double get zoom => transform.value.getMaxScaleOnAxis();
  bool get ready => imageSize != null && _side > 0;

  Future<void> _load() async {
    final image = await decodeImageFromList(photo.bytes);
    imageSize = Size(image.width.toDouble(), image.height.toDouble());
    image.dispose();
    if (_disposed) return;
    _reset();
    notifyListeners();
  }

  Size get _cover => avatarCoverSize(imageSize!, turns, _side);

  void _reset() {
    if (ready) transform.value = avatarCenteredTransform(_cover, _side);
  }

  void setSide(double side) {
    if (side == _side) return;
    _side = side;
    _reset();
    notifyListeners();
  }

  void zoomTo(double scale) {
    if (ready) transform.value = avatarZoomTransform(transform.value, scale, _cover, _side);
  }

  void rotate() {
    turns = (turns + 1) % 4;
    _reset();
    notifyListeners();
  }

  Future<void> replace(AvatarPhoto next) {
    photo = next;
    turns = 0;
    imageSize = null;
    notifyListeners();
    return _load();
  }

  Future<AvatarPhoto> capture() async =>
      AvatarPhoto(bytes: await captureAvatarSquare(boundaryKey, _side), name: 'avatar.png');

  @override
  void dispose() {
    _disposed = true;
    transform.dispose();
    super.dispose();
  }
}
