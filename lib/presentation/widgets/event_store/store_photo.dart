import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Square photo of an item, or a plain surface when it has none.
class StorePhoto extends StatelessWidget {
  final String? url;
  final double radius;

  const StorePhoto({super.key, required this.url, this.radius = LuminaFaithDesignSystem.radiusLg});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final empty = ColoredBox(
      color: cs.surfaceContainer,
      child: Center(child: Icon(LucideIcons.package, color: cs.onSurfaceVariant)),
    );

    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: url == null
            ? empty
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (_, _) => ColoredBox(color: cs.surfaceContainer),
                errorWidget: (_, _, _) => empty,
              ),
      ),
    );
  }
}
