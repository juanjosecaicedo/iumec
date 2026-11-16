import '../entities/member_settings.dart';

abstract class MemberSettingsRepository {
  Future<MemberFullProfile> getProfile({required int memberId});

  Future<MemberFullProfile> updateProfile({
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
  });

  Future<MemberPreferences> updatePreferences({
    required int memberId,
    required MemberPreferences preferences,
  });

  Future<MemberFamily> addFamilyMember({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  });

  Future<void> removeFamilyMember({
    required int familyMemberId,
    required int memberId,
  });
}
