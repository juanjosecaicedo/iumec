import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/church.dart';
import '../../providers/member_session_provider.dart';
import '../church_planning_calendar_widget.dart';

/// The planning calendar, shown only to members of this church.
class ChurchDetailPlanning extends StatelessWidget {
  final Church church;
  const ChurchDetailPlanning({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    return Consumer<MemberSessionProvider>(
      builder: (context, session, _) {
        final profile = session.profile;
        if (profile == null || profile.churchId?.toString() != church.id) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: ChurchPlanningCalendarWidget(
            church: church,
            documentNumber: profile.documentNumber,
          ),
        );
      },
    );
  }
}
