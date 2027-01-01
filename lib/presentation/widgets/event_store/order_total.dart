import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'store_format.dart';

/// What the member will pay, and until when it waits for them.
class OrderTotal extends StatelessWidget {
  final double total;
  final double shippingCost;
  final bool isShipping;
  final DateTime? deadline;

  const OrderTotal({super.key, required this.total, required this.shippingCost, required this.isShipping, this.deadline});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final note = isShipping
        ? context.tr('Pagas cuando la iglesia te lo entregue o coordine el envío contigo.')
        : deadline == null
            ? context.tr('Pagas al recogerlo.')
            : context
                .tr('Pagas al recogerlo, a más tardar el {fecha}. Después queda libre para otra persona.')
                .replaceAll('{fecha}', StoreFormat.day(context, deadline!));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
      if (shippingCost > 0)
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(context.tr('Envío'), style: muted),
          Text(StoreFormat.money(shippingCost), style: muted),
        ]),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(context.tr('Total'), style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(StoreFormat.money(total + shippingCost), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ]),
      Text(note, style: muted),
    ]);
  }
}
