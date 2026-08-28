import 'package:injectable/injectable.dart';
import '../../domain/entities/create_volunteer_enrollment_params.dart';
import '../../domain/entities/volunteer_enrollment.dart';
import '../../domain/entities/volunteer_enrollment_page.dart';
import '../../domain/entities/volunteer_opportunity.dart';
import '../../domain/entities/volunteer_opportunity_page.dart';
import '../../domain/repositories/volunteer_repository.dart';
import '../sources/remote/volunteer_remote_data_source.dart';

@LazySingleton(as: VolunteerRepository)
class VolunteerRepositoryImpl implements VolunteerRepository {
  final VolunteerRemoteDataSource _remote;
  const VolunteerRepositoryImpl(this._remote);

  @override
  Future<VolunteerOpportunityPage> getOpportunities({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _remote.getOpportunities(memberId: memberId, page: page, perPage: perPage);

  @override
  Future<VolunteerOpportunity> getOpportunityDetail({
    required int id,
    required int memberId,
  }) => _remote.getOpportunityDetail(id: id, memberId: memberId);

  @override
  Future<VolunteerEnrollmentPage> getEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _remote.getEnrollments(memberId: memberId, page: page, perPage: perPage);

  @override
  Future<VolunteerEnrollment> createEnrollment(
    CreateVolunteerEnrollmentParams params,
  ) => _remote.createEnrollment(params);

  @override
  Future<VolunteerEnrollment> cancelEnrollment({
    required int id,
    required int memberId,
  }) => _remote.cancelEnrollment(id: id, memberId: memberId);
}
