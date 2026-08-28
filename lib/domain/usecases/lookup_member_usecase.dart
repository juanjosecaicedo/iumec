import 'package:injectable/injectable.dart';
import '../entities/member_profile.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class LookupMemberUseCase {
  final AppointmentRepository _repository;
  const LookupMemberUseCase(this._repository);

  Future<MemberProfile> call(String documentNumber) =>
      _repository.lookupMember(documentNumber);
}
