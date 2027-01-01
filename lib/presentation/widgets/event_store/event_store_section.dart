import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/event_store/event_store.dart';
import '../../providers/event_store_provider.dart';
import '../../providers/member_session_provider.dart';
import 'event_store_routes.dart';
import 'store_item_tile.dart';

/// The items an event sells, inside its detail. Shows nothing when it sells none.
class EventStoreSection extends StatefulWidget {
  final int eventId;
  const EventStoreSection({super.key, required this.eventId});

  @override
  State<EventStoreSection> createState() => _EventStoreSectionState();
}

class _EventStoreSectionState extends State<EventStoreSection> {
  // Lives as long as the event is open, and so does what the member chose.
  final EventStoreProvider? _provider = sl.isRegistered<EventStoreProvider>() ? sl<EventStoreProvider>() : null;

  @override
  void initState() {
    super.initState();
    _provider?.load(widget.eventId, memberId: sl<MemberSessionProvider>().profile?.id);
  }

  @override
  void dispose() {
    _provider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    if (provider == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final items = provider.store?.items ?? const <StoreItem>[];
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(
                    context.tr('Artículos'),
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(onPressed: () => openEventStore(context, provider), child: Text(context.tr('Ver todos'))),
              ]),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
                  for (final item in items)
                    SizedBox(width: 148, child: StoreItemTile(item: item, onTap: () => openStoreItem(context, provider, item))),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}
