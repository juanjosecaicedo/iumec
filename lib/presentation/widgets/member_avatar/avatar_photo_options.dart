import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'avatar_photo_picking.dart';

/// Take a photo or choose one from the gallery, with a note on who sees it.
class AvatarPhotoOptions extends StatelessWidget {
  final ValueChanged<ImageSource> onPick;

  const AvatarPhotoOptions({super.key, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canTakeAvatarPhoto)
          _Option(
            icon: Icons.photo_camera_outlined,
            title: context.tr('Tomar una foto'),
            subtitle: context.tr('Usa la cámara frontal'),
            onTap: () => onPick(ImageSource.camera),
          ),
        _Option(
          icon: Icons.photo_library_outlined,
          title: context.tr('Elegir de la galería'),
          subtitle: context.tr('JPG o PNG, hasta 5 MB'),
          onTap: () => onPick(ImageSource.gallery),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: cs.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('Tu foto solo la ven los miembros y líderes de tu iglesia. Puedes quitarla cuando quieras.'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Option({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        minTileHeight: 64,
        leading: CircleAvatar(backgroundColor: cs.surfaceContainer, child: Icon(icon, color: cs.onSurface)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}
