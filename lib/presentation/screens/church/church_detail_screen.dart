import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../../providers/events_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../widgets/church_avatar.dart';
import '../../widgets/church_planning_calendar_widget.dart';
import '../../widgets/events/event_card_widget.dart';
import '../events/event_detail_screen.dart';
import '../events/event_list_screen.dart';

import '../../../core/l10n/app_strings.dart';
class ChurchDetailScreen extends StatefulWidget {
  final Church church;

  const ChurchDetailScreen({super.key, required this.church});

  @override
  State<ChurchDetailScreen> createState() => _ChurchDetailScreenState();
}

class _ChurchDetailScreenState extends State<ChurchDetailScreen> {
  late final EventsProvider _eventsProvider;

  @override
  void initState() {
    super.initState();
    sl<MemberSessionProvider>().init();
    _eventsProvider = EventsProvider(sl());
    _eventsProvider.loadEvents(churchId: int.tryParse(widget.church.id));
  }

  @override
  void dispose() {
    _eventsProvider.dispose();
    super.dispose();
  }

  Color _parseColor() {
    try {
      final hex = widget.church.color?.replaceAll('#', '') ?? '2A6C00';
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return LuminaFaithDesignSystem.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final church = widget.church;
    final color = _parseColor();
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _eventsProvider),
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            church.name,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Church Header Card Banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(margin),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.18),
                      color.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ChurchAvatar(
                          churchName: church.name,
                          logoUrl: church.logoUrl,
                          backgroundColor: color,
                          radius: 28,
                          fontSize: 24,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                church.name,
                                style: Theme.of(context).textTheme.headlineMedium!
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(
                                    LuminaFaithDesignSystem.radiusFull,
                                  ),
                                ),
                                child: Text(
                                  church.typeLabel.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (church.city != null || church.state != null)
                      _infoRow(
                        Icons.location_city_outlined,
                        [
                          church.city,
                          church.state,
                        ].whereType<String>().join(', '),
                        color,
                      ),
                    if (church.address != null) ...[
                      const SizedBox(height: 6),
                      _infoRow(
                        Icons.location_on_outlined,
                        church.address!,
                        color,
                      ),
                    ],
                    if (church.email != null) ...[
                      const SizedBox(height: 6),
                      _infoRow(Icons.mail_outline, church.email!, color),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Section 1: "Próximos Eventos" Horizontal Carousel
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('Próximos Eventos'),
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventListScreen(
                            churchId: int.tryParse(church.id),
                            churchName: church.name,
                          ),
                        ),
                      ),
                      child: Text(context.tr('Ver Todos')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              Consumer<EventsProvider>(
                builder: (context, provider, _) {
                  if (provider.status == EventsStatus.loading) {
                    return const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (provider.events.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: margin,
                        vertical: 12,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusDefault,
                          ),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_note,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.tr('No hay eventos programados en esta sede.'),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: margin),
                      itemCount: provider.events.length,
                      itemBuilder: (context, index) {
                        final event = provider.events[index];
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
                  );
                },
              ),

              // Section: Planeación de la iglesia (Visible solo para miembros de esta iglesia)
              Consumer<MemberSessionProvider>(
                builder: (context, session, _) {
                  final profile = session.profile;
                  final isMemberOfThisChurch =
                      profile != null &&
                      profile.churchId != null &&
                      profile.churchId.toString() == church.id;

                  if (!isMemberOfThisChurch) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    children: [
                      const SizedBox(height: 24),
                      ChurchPlanningCalendarWidget(
                        church: church,
                        documentNumber: profile.documentNumber,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Section 2: "Servicios"
              if (church.services.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Horarios de Servicios'),
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...church.services.map(
                        (s) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusDefault,
                            ),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outlineVariant,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(
                                    LuminaFaithDesignSystem.radiusFull,
                                  ),
                                ),
                                child: Text(
                                  s.dayName,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${s.timeRange} — ${s.name}',
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
