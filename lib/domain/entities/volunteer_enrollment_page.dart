import 'volunteer_enrollment.dart';

class VolunteerEnrollmentPage {
  final List<VolunteerEnrollment> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const VolunteerEnrollmentPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
