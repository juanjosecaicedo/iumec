import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/event_store.dart';
import '../../providers/event_store_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/event_store/event_store_routes.dart';
import '../../widgets/event_store/store_item_tile.dart';
import '../../widgets/event_store/wrap_grid.dart';
import 'my_purchases_shell_screen.dart';

/// Everything an event sells.
class EventStoreScreen extends StatelessWidget {
  const EventStoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventStoreProvider>();
    final units = provider.units;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Artículos')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const MyPurchasesShellScreen())),
            child: Text(context.tr('Mis apartados')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), children: [
        ChallengeReadable(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 18, children: [
            Text(
              context.tr('Apártalos aquí y págalos al recibirlos.'),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            WrapGrid(children: [
              for (final item in provider.store?.items ?? const <StoreItem>[])
                StoreItemTile(item: item, onTap: () => openStoreItem(context, provider, item)),
            ]),
          ]),
        ),
      ]),
      bottomNavigationBar: units == 0
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ChallengeReadable(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  FilledButton(
                    onPressed: () => openEventOrder(context, provider),
                    child: Text(context.tr('Ver lo que elegí ({n})').replaceAll('{n}', '$units')),
                  ),
                ]),
              ),
            ),
    );
  }
}
