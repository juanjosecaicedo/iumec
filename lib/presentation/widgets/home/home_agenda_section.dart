import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/next_service.dart';
import '../../../domain/entities/public_event.dart';
import '../../providers/churches_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/events/event_detail_screen.dart';
import 'home_agenda_row.dart';
import 'home_section_header.dart';

/// The next service and the next events, by date.
class HomeAgendaSection extends StatelessWidget {
  static const maxEvents = 2;

  final VoidCallback onViewSchedules;
  const HomeAgendaSection({super.key, required this.onViewSchedules});

  /// "IUMEC Guachené" is "Guachené" here: every church is IUMEC.
  static String shortChurch(String name) {
    final short = name.replaceAll('IUMEC', '').trim();
    return short.isEmpty ? name : short;
  }

  void _openEvent(BuildContext context, PublicEvent event) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<EventsProvider>(),
        child: EventDetailScreen(event: event),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final churchId = context.watch<MemberSessionProvider>().profile?.churchId;
    final next = nextServiceOf(context.watch<ChurchesProvider>().churches, churchId: churchId, now: now);
    final events = context.watch<EventsProvider>().events.where((e) => e.startDate.isAfter(now)).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final rows = [
      if (next != null)
        HomeAgendaRow(
          date: next.startsAt,
          title: next.service.name.trim().isEmpty ? context.tr('Culto') : next.service.name.trim(),
          place: shortChurch(next.church.name),
          onTap: onViewSchedules,
        ),
      for (final event in events.take(maxEvents))
        HomeAgendaRow(
          date: event.startDate,
          title: event.title,
          place: shortChurch(event.church?['name'] as String? ?? event.location ?? ''),
          onTap: () => _openEvent(context, event),
        ),
    ]..sort((a, b) => a.date.compareTo(b.date));
    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeSectionHeader(
            title: context.tr('Próximos encuentros'),
            actionLabel: context.tr('Ver horarios'),
            onAction: onViewSchedules,
          ),
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1, indent: 62),
            row,
          ],
        ],
      ),
    );
  }
}
