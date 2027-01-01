import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/event_store/event_store.dart';
import '../../providers/event_store_provider.dart';
import '../../screens/event_store/event_order_screen.dart';
import '../../screens/event_store/event_store_screen.dart';
import '../../screens/event_store/store_item_screen.dart';

/// Name of every step of the store, to leave them all at once.
const eventStoreRoute = 'event-store';

/// Every step of the store shares the provider of the event it came from.
Future<void> _open(BuildContext context, EventStoreProvider provider, Widget screen) => Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: eventStoreRoute),
        builder: (_) => ChangeNotifierProvider.value(value: provider, child: screen),
      ),
    );

Future<void> openEventStore(BuildContext context, EventStoreProvider provider) =>
    _open(context, provider, const EventStoreScreen());

Future<void> openStoreItem(BuildContext context, EventStoreProvider provider, StoreItem item) =>
    _open(context, provider, StoreItemScreen(item: item));

Future<void> openEventOrder(BuildContext context, EventStoreProvider provider) =>
    _open(context, provider, const EventOrderScreen());
