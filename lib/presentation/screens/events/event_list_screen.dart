import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../providers/events_provider.dart';
import '../../widgets/events/event_card_widget.dart';
import '../../widgets/events/my_event_registrations_tab_shell.dart';
import 'event_detail_screen.dart';

import '../../../core/l10n/app_strings.dart';
class EventListScreen extends StatefulWidget {
  final int? churchId;
  final String? churchName;

  const EventListScreen({super.key, this.churchId, this.churchName});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  late final EventsProvider _eventsProvider;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _eventsProvider = EventsProvider(sl());
    _eventsProvider.loadEvents(churchId: widget.churchId);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _eventsProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return ChangeNotifierProvider.value(
      value: _eventsProvider,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.churchName != null
                ? 'Eventos ${widget.churchName}'
                : 'Eventos e Inscripciones',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        body: Consumer<EventsProvider>(
          builder: (context, provider, _) {
            return RefreshIndicator(
              onRefresh: () => provider.loadEvents(
                churchId: widget.churchId,
                forceRefresh: true,
              ),
              child: CustomScrollView(
                slivers: [
                  // Top Search & Category Filters Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(margin, 16, margin, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: LuminaFaithDesignSystem.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.churchName ??
                                    context.tr('Todas las Sedes IUMEC'),
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('Explora las Próximas Reuniones'),
                            style: Theme.of(context).textTheme.headlineLarge!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _searchCtrl,
                            onChanged: (val) => provider.setSearchQuery(val),
                            textInputAction: TextInputAction.search,
                            decoration: LuminaFaithDesignSystem.fieldDecoration(
                              label: context.tr('Buscar evento'),
                              hint: 'Ej. Conferencia, Campamento, Culto...',
                              icon: Icons.search,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category Chips Carousel
                          SizedBox(
                            height: 36,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: provider.categories.length,
                              itemBuilder: (context, index) {
                                final cat = provider.categories[index];
                                final isSelected =
                                    provider.selectedCategory == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    selected: isSelected,
                                    label: Text(cat),
                                    checkmarkColor: Colors.white,
                                    labelStyle: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : LuminaFaithDesignSystem
                                                .onBackground,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      fontSize: 12,
                                    ),
                                    backgroundColor: LuminaFaithDesignSystem
                                        .surfaceContainerLowest,
                                    selectedColor:
                                        LuminaFaithDesignSystem.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        LuminaFaithDesignSystem.radiusFull,
                                      ),
                                      side: BorderSide(
                                        color: isSelected
                                            ? LuminaFaithDesignSystem.primary
                                            : LuminaFaithDesignSystem
                                                  .cardBorderColor,
                                      ),
                                    ),
                                    onSelected: (_) =>
                                        provider.setCategory(cat),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Loading State
                  if (provider.status == EventsStatus.loading)
                    const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  // Error State
                  else if (provider.status == EventsStatus.error)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: LuminaFaithDesignSystem.error,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              provider.errorMessage ??
                                  'Error al cargar los eventos.',
                              style: Theme.of(context).textTheme.bodyMedium!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () =>
                                  provider.loadEvents(forceRefresh: true),
                              child: Text(context.tr('Reintentar')),
                            ),
                          ],
                        ),
                      ),
                    )
                  // Empty State
                  else if (provider.events.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 48,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.tr('No hay eventos disponibles en este momento.'),
                              style: Theme.of(context).textTheme.bodyLarge!,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Horizontal Carousel Section: "Eventos Destacados"
                    if (provider.featuredEvents.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(margin, 12, margin, 8),
                          child: Text(
                            context.tr('Eventos Destacados'),
                            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 290,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: margin),
                            itemCount: provider.featuredEvents.length,
                            itemBuilder: (context, index) {
                              final event = provider.featuredEvents[index];
                              return EventCardWidget(
                                event: event,
                                mode: EventCardMode.horizontalLarge,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EventDetailScreen(
                                      event: event,
                                      provider: provider,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],

                    // Vertical List Section: "Próximos Eventos"
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(margin, 20, margin, 8),
                        child: Text(
                          context.tr('Próximos Eventos'),
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: margin),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final event = provider.events[index];
                          return EventCardWidget(
                            event: event,
                            mode: EventCardMode.verticalList,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventDetailScreen(
                                  event: event,
                                  provider: provider,
                                ),
                              ),
                            ),
                          );
                        }, childCount: provider.events.length),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'event_list_fab',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MyEventRegistrationsTabShell(),
              ),
            );
          },
          backgroundColor: LuminaFaithDesignSystem.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.confirmation_number_outlined),
          label: Text(
            context.tr('Mis Inscripciones'),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
