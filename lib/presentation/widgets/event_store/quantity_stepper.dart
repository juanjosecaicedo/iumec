import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'store_format.dart';

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final int max;
  final int stock;
  final ValueChanged<int> onChanged;

  const QuantityStepper({super.key, required this.quantity, required this.max, required this.stock, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.tr('Cantidad'), style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(StoreFormat.left(context, stock), style: TextStyle(color: cs.onSurfaceVariant)),
        ]),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: cs.outline),
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: context.tr('Quitar uno'),
            onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 28,
            child: Semantics(
              liveRegion: true,
              child: Text('$quantity', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: context.tr('Agregar uno'),
            onPressed: quantity < max ? () => onChanged(quantity + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ]),
      ),
    ]);
  }
}
