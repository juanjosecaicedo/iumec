import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/event_store/event_store.dart';
import 'store_format.dart';
import 'store_photo.dart';

/// Photo, name and price of an item, and a note when few are left.
class StoreItemTile extends StatelessWidget {
  final StoreItem item;
  final VoidCallback onTap;

  const StoreItemTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurface);
    final note = item.stock == 0
        ? context.tr('Agotado')
        : item.isLowStock
            ? StoreFormat.left(context, item.stock)
            : null;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(opacity: item.stock == 0 ? 0.5 : 1, child: StorePhoto(url: item.imageUrl)),
            const SizedBox(height: 8),
            Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.copyWith(fontWeight: FontWeight.w600)),
            Text(StoreFormat.money(item.price), style: text),
            if (note != null) Text(note, style: text.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
