import 'volunteer_opportunity.dart';

class VolunteerOpportunityPage {
  final List<VolunteerOpportunity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const VolunteerOpportunityPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
