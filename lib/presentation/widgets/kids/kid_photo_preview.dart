import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';

/// The chosen photo in a circle, or a camera icon while there is none.
class KidPhotoPreview extends StatelessWidget {
  final KidPhoto? photo;
  final double size;
  const KidPhotoPreview({super.key, required this.photo, this.size = 112});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.surfaceContainer, shape: BoxShape.circle),
      child: Icon(Icons.add_a_photo_outlined, color: scheme.onSurfaceVariant),
    );
    if (photo == null) return placeholder;
    return ClipOval(
      child: Image.memory(
        photo!.bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        semanticLabel: context.tr('Foto de la persona autorizada'),
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}
