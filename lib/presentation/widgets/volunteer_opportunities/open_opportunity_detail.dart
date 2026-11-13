import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';
import '../../providers/volunteer_opportunities_provider.dart';
import '../../providers/volunteer_opportunity_detail_provider.dart';
import '../../screens/volunteer_opportunity_detail_screen.dart';

void openOpportunityDetail(
  BuildContext context, {
  required int opportunityId,
  required int memberId,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(
            value: sl<MyVolunteerEnrollmentsProvider>(),
          ),
          ChangeNotifierProvider(
            create: (_) => sl<VolunteerOpportunityDetailProvider>(),
          ),
        ],
        child: VolunteerOpportunityDetailScreen(
          opportunityId: opportunityId,
          memberId: memberId,
          onEnrolled: () {
            context.read<MyVolunteerEnrollmentsProvider>().refresh(memberId);
            context.read<VolunteerOpportunitiesProvider>().refresh(memberId);
          },
        ),
      ),
    ),
  );
}
