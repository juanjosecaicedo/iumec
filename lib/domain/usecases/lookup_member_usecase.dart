import '../entities/member_profile.dart';
import '../repositories/appointment_repository.dart';

class LookupMemberUseCase {
  final AppointmentRepository _repository;
  const LookupMemberUseCase(this._repository);

  Future<MemberProfile> call(String documentNumber) =>
      _repository.lookupMember(documentNumber);
}
