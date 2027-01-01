import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/event_store.dart';
import '../../providers/event_store_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_split_layout.dart';
import '../../widgets/event_store/event_store_routes.dart';
import '../../widgets/event_store/quantity_stepper.dart';
import '../../widgets/event_store/store_format.dart';
import '../../widgets/event_store/store_photo.dart';
import '../../widgets/event_store/variant_chips.dart';

/// One item: its photo, the size and how many.
class StoreItemScreen extends StatefulWidget {
  final StoreItem item;
  const StoreItemScreen({super.key, required this.item});

  @override
  State<StoreItemScreen> createState() => _StoreItemScreenState();
}

class _StoreItemScreenState extends State<StoreItemScreen> {
  late StoreVariant _variant = widget.item.variants.firstWhere((v) => v.stock > 0, orElse: () => widget.item.variants.first);
  int _quantity = 1;

  Future<void> _add(EventStoreProvider provider, int quantity) async {
    provider.add(_variant, quantity);
    Navigator.of(context).pop();
    await openEventOrder(context, provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventStoreProvider>();
    final item = widget.item;
    final theme = Theme.of(context);
    final room = provider.roomFor(_variant);
    final quantity = min(_quantity, room);
    final label = _variant.stock == 0
        ? context.tr('Agotado')
        : room == 0
            ? context.tr('Ya elegiste todo lo disponible')
            : context.tr('Agregar por {valor}').replaceAll('{valor}', StoreFormat.money(item.price * quantity));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Artículo'))),
      body: ChallengeSplitLayout(
        primary: [
          Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: StorePhoto(url: item.imageUrl)),
          ),
        ],
        secondary: [
          const SizedBox(height: 20),
          Text(item.name, style: theme.textTheme.headlineSmall!.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(StoreFormat.money(item.price), style: theme.textTheme.headlineSmall!.copyWith(fontSize: 20, fontWeight: FontWeight.w600)),
          if (item.description != null) ...[
            const SizedBox(height: 8),
            Text(item.description!, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ],
          if (item.hasOptions) ...[
            const SizedBox(height: 20),
            VariantChips(variants: item.variants, selected: _variant, onSelect: (v) => setState(() {
              _variant = v;
              _quantity = 1;
            })),
          ],
          const SizedBox(height: 20),
          if (room > 0)
            QuantityStepper(quantity: quantity, max: room, stock: _variant.stock, onChanged: (q) => setState(() => _quantity = q)),
        ],
        action: SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: quantity > 0 ? () => _add(provider, quantity) : null, child: Text(label)),
        ),
      ),
    );
  }
}
