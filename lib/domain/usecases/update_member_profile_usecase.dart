import 'package:injectable/injectable.dart';
import '../entities/member_settings.dart';
import '../repositories/member_settings_repository.dart';

@lazySingleton
class UpdateMemberProfileUseCase {
  final MemberSettingsRepository _repository;
  const UpdateMemberProfileUseCase(this._repository);

  Future<MemberFullProfile> call({
    required int memberId,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? birthDate,
    String? gender,
    String? maritalStatus,
    String? emergencyContact,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) => _repository.updateProfile(
        memberId: memberId,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        address: address,
        birthDate: birthDate,
        gender: gender,
        maritalStatus: maritalStatus,
        emergencyContact: emergencyContact,
        emergencyContactPhone: emergencyContactPhone,
        emergencyContactRelationship: emergencyContactRelationship,
      );
}
