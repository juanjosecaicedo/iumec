import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/delivery_method.dart';
import '../../providers/event_store_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_split_layout.dart';
import '../../widgets/event_store/cart_lines.dart';
import '../../widgets/event_store/delivery_choice.dart';
import '../../widgets/event_store/order_total.dart';
import '../../widgets/event_store/place_order_mixin.dart';
import '../../widgets/event_store/shipping_fields.dart';

/// What the member chose, how they receive it and the button that sets it aside.
class EventOrderScreen extends StatefulWidget {
  const EventOrderScreen({super.key});

  @override
  State<EventOrderScreen> createState() => _EventOrderScreenState();
}

class _EventOrderScreenState extends State<EventOrderScreen> with PlaceOrderMixin {
  DeliveryMethod? _chosen;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventStoreProvider>();
    final store = provider.store;
    final cart = provider.cart;

    if (store == null || cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Lo que elegiste'))),
        body: Center(child: Text(context.tr('Aún no has elegido artículos.'))),
      );
    }

    final method = _chosen ?? store.deliveryMethods.first;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Lo que elegiste'))),
      body: Form(
        key: formKey,
        child: ChallengeSplitLayout(
          primary: [
            CartLines(lines: cart, onRemove: provider.remove),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('Agregar más'))),
            ),
          ],
          secondary: [
            const SizedBox(height: 16),
            DeliveryChoice(
              methods: store.deliveryMethods,
              selected: method,
              onSelect: (value) => setState(() => _chosen = value),
            ),
            if (method.isShipping) ...[
              const SizedBox(height: 16),
              ShippingFields(address: address, phone: phone, notes: notes),
            ],
            const SizedBox(height: 20),
            OrderTotal(
              total: provider.total,
              shippingCost: method.cost,
              isShipping: method.isShipping,
              deadline: store.orderDeadline,
            ),
          ],
          action: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: provider.sending ? null : () => placeOrder(provider, method),
              child: Text(context.tr(provider.sending ? 'Apartando…' : 'Apartar')),
            ),
          ),
        ),
      ),
    );
  }
}
