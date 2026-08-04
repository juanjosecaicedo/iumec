import '../entities/create_volunteer_enrollment_params.dart';
import '../entities/volunteer_enrollment.dart';
import '../entities/volunteer_enrollment_page.dart';
import '../entities/volunteer_opportunity.dart';
import '../entities/volunteer_opportunity_page.dart';

abstract class VolunteerRepository {
  Future<VolunteerOpportunityPage> getOpportunities({
    required int memberId,
    int page = 1,
    int perPage = 15,
  });
  Future<VolunteerOpportunity> getOpportunityDetail({
    required int id,
    required int memberId,
  });
  Future<VolunteerEnrollmentPage> getEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  });
  Future<VolunteerEnrollment> createEnrollment(
    CreateVolunteerEnrollmentParams params,
  );
  Future<VolunteerEnrollment> cancelEnrollment({
    required int id,
    required int memberId,
  });
}
