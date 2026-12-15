import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'church_detail_actions.dart';
import 'church_detail_contact.dart';
import 'church_detail_header_banner.dart';
import 'church_detail_map_preview.dart';
import 'church_detail_planning.dart';
import 'church_upcoming_events_section.dart';
import 'church_week_schedule.dart';

/// The church detail's content: one column on phones; on tablets in
/// landscape and computers, the church on the left and map and events on
/// the right.
class ChurchDetailBody extends StatelessWidget {
  final Church church;
  final double? distanceKm;

  const ChurchDetailBody({super.key, required this.church, this.distanceKm});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = ChallengeBreakpoints.isWide(constraints.maxWidth);
      final margin = wide ? 0.0 : LuminaFaithDesignSystem.getPageMargin(context);
      final hasPoint = church.point != null;

      final info = <Widget>[
        ChurchDetailHeaderBanner(church: church, distanceKm: distanceKm),
        const SizedBox(height: 20),
        ChurchDetailActions(church: church),
        const SizedBox(height: 28),
        ChurchWeekSchedule(services: church.services),
        const SizedBox(height: 28),
        ChurchDetailContact(church: church),
      ];
      final extras = <Widget>[
        ChurchUpcomingEventsSection(church: church),
        ChurchDetailPlanning(church: church),
      ];

      if (!wide) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            if (hasPoint) ChurchDetailMapPreview(church: church, height: 200),
            Padding(
              padding: EdgeInsets.fromLTRB(margin, hasPoint ? 20 : 4, margin, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: info),
            ),
            ...extras,
          ],
        );
      }

      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 5,
                child: ListView(padding: const EdgeInsets.only(bottom: 40), children: info),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 4,
                child: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
                  if (hasPoint) ...[
                    ChurchDetailMapPreview(church: church, height: 280, rounded: true),
                    const SizedBox(height: 24),
                  ],
                  ...extras,
                ]),
              ),
            ]),
          ),
        ),
      );
    });
  }
}
