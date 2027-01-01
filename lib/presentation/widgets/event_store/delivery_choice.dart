import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/event_store/delivery_method.dart';
import 'store_format.dart';

/// The places to pick up and the ways to send that the church offers.
class DeliveryChoice extends StatelessWidget {
  final List<DeliveryMethod> methods;
  final DeliveryMethod selected;
  final ValueChanged<DeliveryMethod> onSelect;

  const DeliveryChoice({super.key, required this.methods, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusMd);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
      Text(context.tr('Cómo lo recibes'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      for (final method in methods)
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: method.id == selected.id,
          child: Material(
            color: method.id == selected.id ? cs.primaryContainer : cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: method.id == selected.id ? cs.primary : cs.outlineVariant),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: () => onSelect(method),
              child: Padding(padding: const EdgeInsets.all(14), child: _Details(method: method)),
            ),
          ),
        ),
    ]);
  }
}

class _Details extends StatelessWidget {
  final DeliveryMethod method;
  const _Details({required this.method});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(method.isShipping ? Icons.local_shipping_outlined : Icons.place_outlined),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(method.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(method.isShipping ? StoreFormat.shipping(context, method.cost) : method.address ?? '', style: muted),
          if (method.instructions != null) Text(method.instructions!, style: muted),
        ]),
      ),
    ]);
  }
}
