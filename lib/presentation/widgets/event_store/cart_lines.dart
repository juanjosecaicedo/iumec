import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/event_store/cart_line.dart';
import '../../../domain/entities/event_store/event_store.dart';
import 'store_format.dart';
import 'store_photo.dart';

/// What the member chose, each with a button to take it out.
class CartLines extends StatelessWidget {
  final List<CartLine> lines;
  final ValueChanged<StoreVariant> onRemove;

  const CartLines({super.key, required this.lines, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(children: [
      for (final line in lines)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
          child: Row(children: [
            SizedBox(width: 64, child: StorePhoto(url: line.item.imageUrl, radius: LuminaFaithDesignSystem.radiusMd)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(line.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${line.quantity} × ${StoreFormat.money(line.item.price)}',
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ]),
            ),
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              tooltip: context.tr('Quitar {nombre}').replaceAll('{nombre}', line.title),
              onPressed: () => onRemove(line.variant),
              icon: Icon(Icons.close, color: cs.onSurfaceVariant),
            ),
          ]),
        ),
    ]);
  }
}
