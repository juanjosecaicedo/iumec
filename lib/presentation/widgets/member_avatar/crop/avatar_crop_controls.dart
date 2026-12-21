import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Hint, zoom slider and the "Girar" / "Otra foto" buttons, on the dark
/// crop screen (white content over the photo, as the design rules allow).
class AvatarCropControls extends StatelessWidget {
  final double zoom;
  final ValueChanged<double> onZoom;
  final VoidCallback onRotate;
  final VoidCallback onOtherPhoto;

  /// Null while the photo loads or is being saved.
  final VoidCallback? onSave;

  const AvatarCropControls({
    super.key,
    required this.zoom,
    required this.onZoom,
    required this.onRotate,
    required this.onOtherPhoto,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final dim = Colors.white.withValues(alpha: 0.75);
    final button = OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
      minimumSize: const Size(0, 48),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr('Arrastra y pellizca para centrar tu rostro en el círculo'),
          textAlign: TextAlign.center,
          style: TextStyle(color: dim, fontSize: 14),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.zoom_out, color: dim, size: 20),
            Expanded(
              child: Slider(
                value: zoom.clamp(1.0, 4.0),
                min: 1,
                max: 4,
                label: context.tr('Zoom'),
                onChanged: onZoom,
              ),
            ),
            Icon(Icons.zoom_in, color: dim, size: 20),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: button,
                onPressed: onRotate,
                icon: const Icon(Icons.rotate_left),
                label: Text(context.tr('Girar')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: button,
                onPressed: onOtherPhoto,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(context.tr('Otra foto')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: onSave,
            icon: const Icon(Icons.check),
            label: Text(context.tr('Guardar foto')),
          ),
        ),
      ],
    );
  }
}
