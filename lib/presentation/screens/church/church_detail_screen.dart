import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/church.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../providers/events_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../widgets/churches/church_detail_body.dart';
import '../../widgets/churches/church_share.dart';

/// One church: where it is, how to get there and contact it, when it meets,
/// its upcoming events and (for its own members) the planning calendar.
class ChurchDetailScreen extends StatefulWidget {
  final Church church;

  /// Distance from the member, when the list already knew it.
  final double? distanceKm;

  const ChurchDetailScreen({super.key, required this.church, this.distanceKm});

  static Future<void> open(BuildContext context, ChurchDirectoryEntry entry) =>
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChurchDetailScreen(church: entry.church, distanceKm: entry.distanceKm),
        ),
      );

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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _eventsProvider),
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
      ],
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: [
            IconButton(
              tooltip: context.tr('Compartir sede'),
              icon: const Icon(Icons.ios_share),
              onPressed: () => ChurchShare.share(context, church),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: ChurchDetailBody(church: church, distanceKm: widget.distanceKm),
      ),
    );
  }
}
