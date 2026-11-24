import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/utils/color_utils.dart';
import '../../../domain/entities/church.dart';
import '../../providers/events_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../widgets/church_planning_calendar_widget.dart';
import '../../widgets/churches/church_detail_header_banner.dart';
import '../../widgets/churches/church_services_schedule_widget.dart';
import '../../widgets/churches/church_upcoming_events_section.dart';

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
    _eventsProvider = EventsProvider(sl())
      ..loadEvents(churchId: int.tryParse(widget.church.id));
  }

  @override
  void dispose() {
    _eventsProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final church = widget.church;
    final cs = Theme.of(context).colorScheme;
    final color = parseHexColor(church.color, fallback: cs.primary);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _eventsProvider),
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: cs.surfaceContainerLowest,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: cs.onSurface),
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
              ChurchDetailHeaderBanner(church: church, color: color),
              const SizedBox(height: 24),
              ChurchUpcomingEventsSection(church: church),
              _buildPlanningSection(church),
              const SizedBox(height: 24),
              ChurchServicesScheduleWidget(
                services: church.services,
                churchColor: color,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanningSection(Church church) =>
      Consumer<MemberSessionProvider>(
        builder: (context, session, _) {
          final profile = session.profile;
          if (profile?.churchId?.toString() != church.id)
            return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: ChurchPlanningCalendarWidget(
              church: church,
              documentNumber: profile!.documentNumber,
            ),
          );
        },
      );
}
